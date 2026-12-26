import 'dart:async';

import 'package:dio/dio.dart';

import '../auth/session_store.dart';
import '../models.dart';
import 'api_exception.dart';

/// HTTP client for the backend. Adds the access token, refreshes it shortly before it expires or when the
/// server rejects it, and retries the call once. Every failure is thrown as [ApiException].
class ApiClient {
  ApiClient({required String baseUrl, required this.store, HttpClientAdapter? adapter, DateTime Function()? clock})
    : _now = clock ?? DateTime.now,
      _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
      ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  /// Refresh this long before the access token expires.
  static const refreshMargin = Duration(seconds: 30);

  final SessionStore store;
  final Dio _dio;
  final DateTime Function() _now;

  Tokens? _tokens;
  User? _user;
  Future<Tokens>? _refreshing;

  /// Called when the session can no longer be refreshed (the user must log in again).
  void Function()? onSessionExpired;

  /// Called after a refresh, with the user as the server now sees them.
  void Function(User user)? onUserRefreshed;

  bool get hasSession => _tokens != null;
  Tokens? get tokens => _tokens;

  /// Starts using [session] and saves it.
  Future<void> startSession(Tokens tokens, User user) async {
    _tokens = tokens;
    _user = user;
    await store.write(StoredSession(tokens, user));
  }

  /// Uses a session already saved (app start), without writing it again.
  void resumeSession(StoredSession session) {
    _tokens = session.tokens;
    _user = session.user;
  }

  /// Saves an updated profile together with the current tokens.
  Future<void> saveUser(User user) async {
    _user = user;
    final t = _tokens;
    if (t != null) await store.write(StoredSession(t, user));
  }

  Future<void> endSession() async {
    _tokens = null;
    _user = null;
    await store.clear();
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query, bool auth = true}) =>
      request('GET', path, query: query, auth: auth);

  Future<dynamic> post(String path, {Object? body, bool auth = true}) => request('POST', path, body: body, auth: auth);

  Future<dynamic> put(String path, {Object? body}) => request('PUT', path, body: body);

  Future<dynamic> patch(String path, {Object? body}) => request('PATCH', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) => request('DELETE', path, body: body);

  /// Sends a request and returns the decoded JSON body (null for 204).
  Future<dynamic> request(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool auth = true,
  }) async {
    try {
      if (!auth) return (await _send(method, path, body, query, null)).data;

      var token = await _validAccessToken();
      try {
        return (await _send(method, path, body, query, token)).data;
      } on DioException catch (e) {
        if (e.response?.statusCode != 401) rethrow;
        // the server rejected the token (revoked, clock skew): refresh once and retry
        token = (await _refresh(token)).accessToken;
        return (await _send(method, path, body, query, token)).data;
      }
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Response<dynamic>> _send(
    String method,
    String path,
    Object? body,
    Map<String, dynamic>? query,
    String? token,
  ) => _dio.request<dynamic>(
    path,
    data: body,
    queryParameters: query,
    options: Options(method: method, headers: {if (token != null) 'Authorization': 'Bearer $token'}),
  );

  Future<String> _validAccessToken() async {
    final t = _tokens;
    if (t == null) throw const ApiException(ApiException.sessionExpired, status: 401);
    if (t.accessExpiresAt.isAfter(_now().add(refreshMargin))) return t.accessToken;
    return (await _refresh(t.accessToken)).accessToken;
  }

  /// Refreshes the tokens unless another call already did since [usedAccessToken] was read.
  /// Concurrent callers share one refresh: the server accepts each refresh token only once.
  Future<Tokens> _refresh(String usedAccessToken) {
    final current = _tokens;
    if (current == null) {
      return Future.error(const ApiException(ApiException.sessionExpired, status: 401));
    }
    if (current.accessToken != usedAccessToken) return Future.value(current);
    return _refreshing ??= _doRefresh(current).whenComplete(() => _refreshing = null);
  }

  Future<Tokens> _doRefresh(Tokens current) async {
    final Response<dynamic> res;
    try {
      res = await _send('POST', '/api/auth/refresh', {'refreshToken': current.refreshToken}, null, null);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _expire();
        throw const ApiException(ApiException.sessionExpired, status: 401);
      }
      rethrow;
    }
    // logged out meanwhile
    if (!identical(_tokens, current)) {
      throw const ApiException(ApiException.sessionExpired, status: 401);
    }

    final result = AuthResult.fromJson(res.data as Map<String, dynamic>);
    _tokens = result.tokens;
    _user = result.user;
    await store.write(StoredSession(result.tokens, result.user));
    onUserRefreshed?.call(result.user);
    return result.tokens;
  }

  Future<void> _expire() async {
    if (_tokens == null) return;
    await endSession();
    onSessionExpired?.call();
  }

  /// The user saved with the session.
  User? get user => _user;
}
