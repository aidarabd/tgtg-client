import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:tgtg_core/tgtg_core.dart';

class FakeResponse {
  const FakeResponse(this.status, [this.body, this.headers = const {}]);

  final int status;
  final Object? body;
  final Map<String, String> headers;
}

FakeResponse problem(int status, String code, {Map<String, String> headers = const {}}) =>
    FakeResponse(status, {'status': status, 'title': code, 'detail': code, 'code': code}, headers);

typedef Handler = FutureOr<FakeResponse> Function(RequestOptions r);

/// Answers requests by "METHOD /path"; unknown routes get 404. Records every request.
class FakeBackend implements HttpClientAdapter {
  final routes = <String, Handler>{};
  final requests = <RequestOptions>[];

  void on(String route, Handler handler) => routes[route] = handler;

  List<RequestOptions> calls(String route) => requests.where((r) => '${r.method} ${r.path}' == route).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final handler = routes['${options.method} ${options.path}'];
    final res = handler == null ? const FakeResponse(404) : await handler(options);
    return ResponseBody.fromString(
      res.body == null ? '' : jsonEncode(res.body),
      res.status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
        for (final h in res.headers.entries) h.key: [h.value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> userJson({
  String id = '11111111-1111-1111-1111-111111111111',
  String phone = '+996555123456',
  List<String> roles = const ['Buyer'],
  String? firstName = 'Aidar',
  String? lastName,
  String? email,
}) => {'id': id, 'phone': phone, 'roles': roles, 'firstName': firstName, 'lastName': lastName, 'email': email};

int _tokenCounter = 0;

/// A login/refresh response with fresh, unique tokens.
Map<String, dynamic> authJson({
  Map<String, dynamic>? user,
  bool isNewUser = false,
  Duration accessFor = const Duration(minutes: 30),
}) {
  final n = ++_tokenCounter;
  final now = DateTime.now().toUtc();
  return {
    'accessToken': 'access-$n',
    'accessTokenExpiresAt': now.add(accessFor).toIso8601String(),
    'refreshToken': 'refresh-$n',
    'refreshTokenExpiresAt': now.add(const Duration(days: 30)).toIso8601String(),
    'isNewUser': isNewUser,
    'user': user ?? userJson(),
  };
}

Tokens tokens({
  String access = 'access-0',
  String refresh = 'refresh-0',
  Duration accessFor = const Duration(minutes: 30),
}) {
  final now = DateTime.now();
  return Tokens(
    accessToken: access,
    accessExpiresAt: now.add(accessFor),
    refreshToken: refresh,
    refreshExpiresAt: now.add(const Duration(days: 30)),
  );
}

User user({List<UserRole> roles = const [UserRole.buyer], String? firstName = 'Aidar'}) =>
    User(id: '11111111-1111-1111-1111-111111111111', phone: '+996555123456', roles: roles, firstName: firstName);
