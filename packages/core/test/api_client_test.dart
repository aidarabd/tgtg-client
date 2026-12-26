import 'package:flutter_test/flutter_test.dart';
import 'package:tgtg_core/tgtg_core.dart';

import 'fake_backend.dart';

void main() {
  late FakeBackend backend;
  late MemorySessionStore store;
  late ApiClient api;

  setUp(() {
    backend = FakeBackend();
    store = MemorySessionStore();
    api = ApiClient(baseUrl: 'http://api.test', store: store, adapter: backend);
  });

  String? bearer(int i) => backend.requests[i].headers['Authorization'] as String?;

  test('sends the access token', () async {
    await api.startSession(tokens(access: 'a1'), user());
    backend.on('GET /api/users/me', (_) => FakeResponse(200, userJson()));

    await api.get('/api/users/me');

    expect(bearer(0), 'Bearer a1');
  });

  test('refreshes before the call when the access token is about to expire', () async {
    await api.startSession(tokens(access: 'old', refresh: 'r1', accessFor: const Duration(seconds: 10)), user());
    final fresh = authJson();
    backend.on('POST /api/auth/refresh', (r) {
      expect(r.data, {'refreshToken': 'r1'});
      return FakeResponse(200, fresh);
    });
    backend.on('GET /api/users/me', (_) => FakeResponse(200, userJson()));

    await api.get('/api/users/me');

    expect(backend.requests.map((r) => r.path), ['/api/auth/refresh', '/api/users/me']);
    expect(bearer(1), 'Bearer ${fresh['accessToken']}');
    expect(store.session!.tokens.refreshToken, fresh['refreshToken'], reason: 'rotated token is saved');
  });

  test('a rejected token is refreshed once and the call retried', () async {
    await api.startSession(tokens(access: 'revoked'), user());
    final fresh = authJson();
    backend.on('POST /api/auth/refresh', (_) => FakeResponse(200, fresh));
    backend.on(
      'GET /api/users/me',
      (r) => r.headers['Authorization'] == 'Bearer revoked' ? const FakeResponse(401) : FakeResponse(200, userJson()),
    );

    final me = await api.get('/api/users/me') as Map<String, dynamic>;

    expect(me['phone'], '+996555123456');
    expect(backend.calls('POST /api/auth/refresh'), hasLength(1));
    expect(backend.calls('GET /api/users/me'), hasLength(2));
  });

  test('concurrent calls share one refresh (refresh tokens are single-use)', () async {
    await api.startSession(tokens(access: 'old', accessFor: Duration.zero), user());
    backend.on('POST /api/auth/refresh', (_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return FakeResponse(200, authJson());
    });
    backend.on('GET /api/users/me', (_) => FakeResponse(200, userJson()));

    await Future.wait([for (var i = 0; i < 5; i++) api.get('/api/users/me')]);

    expect(backend.calls('POST /api/auth/refresh'), hasLength(1));
    expect(backend.calls('GET /api/users/me'), hasLength(5));
  });

  test('a refused refresh ends the session', () async {
    await api.startSession(tokens(accessFor: Duration.zero), user());
    var expired = 0;
    api.onSessionExpired = () => expired++;
    backend.on('POST /api/auth/refresh', (_) => problem(401, 'invalid_token'));

    await expectLater(
      api.get('/api/users/me'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', ApiException.sessionExpired)),
    );
    expect(expired, 1);
    expect(store.session, isNull);
    expect(api.hasSession, isFalse);
    expect(backend.calls('GET /api/users/me'), isEmpty);
  });

  test('a network failure during refresh keeps the session', () async {
    await api.startSession(tokens(accessFor: Duration.zero), user());
    backend.on('POST /api/auth/refresh', (_) => const FakeResponse(503));

    await expectLater(api.get('/api/users/me'), throwsA(isA<ApiException>()));
    expect(api.hasSession, isTrue);
    expect(store.session, isNotNull);
  });

  test('problem details become ApiException with code and Retry-After', () async {
    backend.on('POST /api/auth/otp/request', (_) => problem(429, 'too_many_requests', headers: {'retry-after': '42'}));

    await expectLater(
      AuthApi(api).requestCode('+996555123456'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'too_many_requests')
            .having((e) => e.status, 'status', 429)
            .having((e) => e.retryAfterSeconds, 'retryAfter', 42),
      ),
    );
  });

  test('calls that need a session fail without one', () async {
    await expectLater(
      api.get('/api/users/me'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', ApiException.sessionExpired)),
    );
    expect(backend.requests, isEmpty);
  });

  test('connection errors become the network code', () async {
    final offline = ApiClient(baseUrl: 'http://127.0.0.1:1', store: store);
    await expectLater(
      AuthApi(offline).requestCode('+996555123456'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', ApiException.network)),
    );
  });
}
