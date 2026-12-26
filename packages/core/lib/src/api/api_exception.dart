import 'package:dio/dio.dart';

/// An API call failed. [code] is the backend's machine-readable code (e.g. "invalid_code"),
/// or one of the client codes below.
class ApiException implements Exception {
  const ApiException(this.code, {this.status, this.detail, this.retryAfterSeconds});

  /// No connection or timeout.
  static const network = 'network';

  /// The session ended (refresh token invalid, expired or revoked): the user must log in again.
  static const sessionExpired = 'session_expired';

  /// Any other failure without a backend code.
  static const unknown = 'unknown';

  final String code;
  final int? status;
  final String? detail;

  /// From the Retry-After header (e.g. too many SMS requests).
  final int? retryAfterSeconds;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(network);
      default:
        break;
    }

    final res = e.response;
    if (res == null) return ApiException(unknown, detail: e.message);

    final data = res.data;
    final code = data is Map && data['code'] is String ? data['code'] as String : null;
    final detail = data is Map && data['detail'] is String ? data['detail'] as String : null;
    final retry = int.tryParse(res.headers.value('retry-after') ?? '');
    return ApiException(
      code ?? (res.statusCode == 401 ? 'unauthorized' : unknown),
      status: res.statusCode,
      detail: detail,
      retryAfterSeconds: retry,
    );
  }

  @override
  String toString() => 'ApiException($code, status: $status, detail: $detail)';
}
