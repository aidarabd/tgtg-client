import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tgtg_core/tgtg_core.dart';

import 'fake_backend.dart';

void main() {
  late FakeBackend backend;
  late MemorySessionStore store;

  ProviderContainer container({UserRole role = UserRole.buyer}) {
    final c = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          AppConfig(role: role, appName: 'Test', seedColor: const Color(0xFF00AA00), apiBaseUrl: 'http://api.test'),
        ),
        sessionStoreProvider.overrideWithValue(store),
        deviceNameProvider.overrideWithValue(() async => 'Test phone'),
        apiClientProvider.overrideWith((ref) => ApiClient(baseUrl: 'http://api.test', store: store, adapter: backend)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  setUp(() {
    backend = FakeBackend();
    store = MemorySessionStore();
  });

  test('verify signs in with the app role and device', () async {
    final c = container(role: UserRole.courier);
    backend.on('POST /api/auth/otp/verify', (_) => FakeResponse(200, authJson(user: userJson(roles: ['Courier']))));

    final outcome = await c.read(sessionProvider.notifier).verify('+996555123456', '123456');

    expect(outcome, LoginOutcome.signedIn);
    expect(c.read(sessionProvider), isA<SignedIn>());
    final body = backend.requests.single.data as Map;
    expect(body['role'], 'Courier');
    expect(body['deviceName'], 'Test phone');
    expect(body['deviceId'], isNotEmpty);
    expect(store.session, isNotNull);
  });

  test('unknown phone and missing role lead to sign-up', () async {
    final c = container();
    backend.on('POST /api/auth/otp/verify', (_) => problem(404, 'user_not_found'));
    expect(await c.read(sessionProvider.notifier).verify('+996555123456', '1'), LoginOutcome.newAccount);

    backend.on('POST /api/auth/otp/verify', (_) => problem(404, 'role_not_registered'));
    expect(await c.read(sessionProvider.notifier).verify('+996555123456', '1'), LoginOutcome.existingAccount);
    expect(c.read(sessionProvider), isA<SignedOut>());
  });

  test('a wrong code is thrown to the screen', () async {
    final c = container();
    backend.on('POST /api/auth/otp/verify', (_) => problem(400, 'invalid_code'));

    await expectLater(
      c.read(sessionProvider.notifier).verify('+996555123456', '000000'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_code')),
    );
  });

  test('register sends the profile and signs in', () async {
    final c = container();
    backend.on('POST /api/auth/register', (_) => FakeResponse(201, authJson(isNewUser: true)));

    await c.read(sessionProvider.notifier).register(phone: '+996555123456', code: '123456', firstName: 'Aidar');

    final body = backend.requests.single.data as Map;
    expect(body['role'], 'Buyer');
    expect(body['firstName'], 'Aidar');
    expect(body['email'], isNull);
    expect(c.read(sessionProvider), isA<SignedIn>());
  });

  test('restore resumes a saved session and reloads the profile', () async {
    store.session = StoredSession(tokens(), user(firstName: 'Old'));
    backend.on('GET /api/users/me', (_) => FakeResponse(200, userJson(firstName: 'New')));
    final c = container();

    await c.read(sessionProvider.notifier).restore();
    expect((c.read(sessionProvider) as SignedIn).user.firstName, 'Old');

    await pumpEventQueue();
    expect((c.read(sessionProvider) as SignedIn).user.firstName, 'New');
    expect(store.session!.user.firstName, 'New');
  });

  test('restore drops a session of another role or with an expired refresh token', () async {
    store.session = StoredSession(tokens(), user(roles: [UserRole.buyer]));
    final c = container(role: UserRole.courier);
    await c.read(sessionProvider.notifier).restore();
    expect(c.read(sessionProvider), isA<SignedOut>());
    expect(store.session, isNull);

    final old = tokens();
    store.session = StoredSession(
      Tokens(
        accessToken: old.accessToken,
        accessExpiresAt: old.accessExpiresAt,
        refreshToken: old.refreshToken,
        refreshExpiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      user(),
    );
    final c2 = container();
    await c2.read(sessionProvider.notifier).restore();
    expect(c2.read(sessionProvider), isA<SignedOut>());
  });

  test('logout clears the session and revokes the refresh token', () async {
    store.session = StoredSession(tokens(refresh: 'r-logout'), user());
    backend.on('GET /api/users/me', (_) => FakeResponse(200, userJson()));
    backend.on('POST /api/auth/logout', (_) => const FakeResponse(204));
    final c = container();
    await c.read(sessionProvider.notifier).restore();

    await c.read(sessionProvider.notifier).logout();

    expect(c.read(sessionProvider), isA<SignedOut>());
    expect(store.session, isNull);
    expect(backend.calls('POST /api/auth/logout').single.data, {'refreshToken': 'r-logout'});
  });

  test('logout works offline', () async {
    store.session = StoredSession(tokens(), user());
    final c = container();
    await c.read(sessionProvider.notifier).restore();
    backend.routes.clear(); // every call now fails

    await c.read(sessionProvider.notifier).logout();
    expect(c.read(sessionProvider), isA<SignedOut>());
  });

  test('an expired session signs the user out', () async {
    store.session = StoredSession(tokens(accessFor: Duration.zero), user());
    backend.on('POST /api/auth/refresh', (_) => problem(401, 'invalid_token'));
    final c = container();
    await c.read(sessionProvider.notifier).restore();
    await pumpEventQueue(); // the background profile reload hits the refused refresh

    expect(c.read(sessionProvider), isA<SignedOut>());
  });
}
