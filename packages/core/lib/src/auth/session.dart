import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/identity_api.dart';
import '../config.dart';
import '../models.dart';
import 'device.dart';
import 'session_store.dart';

sealed class SessionState {
  const SessionState();
}

class SignedOut extends SessionState {
  const SignedOut({this.previousUser});

  /// Who just logged out (or whose session expired). Screens behind the login can still show them
  /// during the frame before the router moves to the login screen.
  final User? previousUser;
}

class SignedIn extends SessionState {
  const SignedIn(this.user);

  final User user;
}

/// Result of entering the SMS code.
enum LoginOutcome {
  signedIn,

  /// No account for this phone: show sign-up.
  newAccount,

  /// The phone has an account from another app (e.g. a buyer opening the courier app): sign-up adds the role.
  existingAccount,
}

/// Override in main() with the app's config.
final appConfigProvider = Provider<AppConfig>((ref) => throw UnimplementedError('appConfigProvider'));

final sessionStoreProvider = Provider<SessionStore>((ref) => SecureSessionStore());

final deviceNameProvider = Provider<Future<String?> Function()>((ref) => readDeviceName);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(baseUrl: ref.watch(appConfigProvider).apiBaseUrl, store: ref.watch(sessionStoreProvider)),
);

final authApiProvider = Provider<AuthApi>((ref) => AuthApi(ref.watch(apiClientProvider)));

final profileApiProvider = Provider<ProfileApi>((ref) => ProfileApi(ref.watch(apiClientProvider)));

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

/// The signed-in user. Use only on screens behind the login.
final currentUserProvider = Provider<User>((ref) {
  final s = ref.watch(sessionProvider);
  return switch (s) {
    SignedIn(:final user) => user,
    SignedOut(previousUser: final User user) => user,
    SignedOut() => throw StateError('Not signed in'),
  };
});

class SessionController extends Notifier<SessionState> {
  ApiClient get _api => ref.read(apiClientProvider);
  AuthApi get _auth => ref.read(authApiProvider);
  UserRole get _role => ref.read(appConfigProvider).role;

  @override
  SessionState build() {
    final api = ref.watch(apiClientProvider);
    api.onSessionExpired = _signOut;
    api.onUserRefreshed = (user) {
      if (state is SignedIn) state = SignedIn(user);
    };
    return const SignedOut();
  }

  /// Loads the saved session at app start. The profile is reloaded in the background.
  Future<void> restore() async {
    final store = ref.read(sessionStoreProvider);
    final saved = await store.read();
    if (saved == null) return;

    // the refresh token is expired, or the session is from an app of another role
    if (!saved.tokens.refreshExpiresAt.isAfter(DateTime.now()) || !saved.user.roles.contains(_role)) {
      await store.clear();
      return;
    }
    _api.resumeSession(saved);
    state = SignedIn(saved.user);
    unawaited(reloadProfile());
  }

  /// Gets the profile from the server; network errors are ignored (the saved one is shown).
  Future<void> reloadProfile() async {
    try {
      final user = await ref.read(profileApiProvider).me();
      await setUser(user);
    } on ApiException {
      // offline, or the session ended (onSessionExpired already signed out)
    }
  }

  Future<OtpSent> requestCode(String phone) => _auth.requestCode(phone);

  Future<LoginOutcome> verify(String phone, String code) async {
    try {
      await _signIn(await _auth.verify(phone, code, _role, await _device()));
      return LoginOutcome.signedIn;
    } on ApiException catch (e) {
      if (e.code == 'user_not_found') return LoginOutcome.newAccount;
      if (e.code == 'role_not_registered') return LoginOutcome.existingAccount;
      rethrow;
    }
  }

  /// Signs up with the code from [verify] (it stays valid until used).
  Future<void> register({
    required String phone,
    required String code,
    String? firstName,
    String? lastName,
    String? email,
  }) async {
    final r = await _auth.register(
      phone: phone,
      code: code,
      role: _role,
      device: await _device(),
      firstName: firstName,
      lastName: lastName,
      email: email,
    );
    await _signIn(r);
  }

  /// After the profile was edited.
  Future<void> setUser(User user) async {
    if (state is! SignedIn) return;
    await _api.saveUser(user);
    state = SignedIn(user);
  }

  /// Ends the session on the server (best effort: works offline too) and on the device.
  Future<void> logout() async {
    final refresh = _api.tokens?.refreshToken;
    await _api.endSession();
    _signOut();
    if (refresh != null) {
      try {
        await _auth.logout(refresh).timeout(const Duration(seconds: 5));
      } catch (_) {
        // the refresh token expires on its own
      }
    }
  }

  void _signOut() {
    final s = state;
    state = SignedOut(previousUser: s is SignedIn ? s.user : null);
  }

  Future<void> _signIn(AuthResult r) async {
    await _api.startSession(r.tokens, r.user);
    state = SignedIn(r.user);
  }

  Future<DeviceInfo> _device() async {
    final id = await ref.read(sessionStoreProvider).deviceId();
    return DeviceInfo(id, await ref.read(deviceNameProvider)());
  }
}
