import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../models.dart';

/// What is kept between app launches.
class StoredSession {
  const StoredSession(this.tokens, this.user);

  final Tokens tokens;
  final User user;
}

abstract class SessionStore {
  Future<StoredSession?> read();
  Future<void> write(StoredSession session);
  Future<void> clear();

  /// A random id for this installation, kept across logouts (sent to the backend with each login).
  Future<String> deviceId();
}

/// Keychain (iOS) / encrypted shared preferences (Android).
class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage]) : _s = storage ?? const FlutterSecureStorage();

  static const _sessionKey = 'tgtg.session';
  static const _deviceKey = 'tgtg.device_id';

  final FlutterSecureStorage _s;

  @override
  Future<StoredSession?> read() async {
    try {
      final raw = await _s.read(key: _sessionKey);
      if (raw == null) return null;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return StoredSession(
        Tokens.fromJson(j['tokens'] as Map<String, dynamic>),
        User.fromJson(j['user'] as Map<String, dynamic>),
      );
    } catch (_) {
      // unreadable (format change, keystore reset): start signed out
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(StoredSession session) =>
      _s.write(key: _sessionKey, value: jsonEncode({'tokens': session.tokens.toJson(), 'user': session.user.toJson()}));

  @override
  Future<void> clear() => _s.delete(key: _sessionKey);

  @override
  Future<String> deviceId() async {
    final existing = await _s.read(key: _deviceKey);
    if (existing != null) return existing;
    final id = const Uuid().v4();
    await _s.write(key: _deviceKey, value: id);
    return id;
  }
}

/// For tests.
class MemorySessionStore implements SessionStore {
  MemorySessionStore([this.session]);

  StoredSession? session;
  final String _deviceId = const Uuid().v4();

  @override
  Future<StoredSession?> read() async => session;

  @override
  Future<void> write(StoredSession s) async => session = s;

  @override
  Future<void> clear() async => session = null;

  @override
  Future<String> deviceId() async => _deviceId;
}
