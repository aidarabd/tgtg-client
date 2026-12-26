import 'package:flutter/widgets.dart';

import '../api/api_exception.dart';
import '../l10n/core_localizations.dart';

/// A message for the user for any error thrown by the API layer.
String errorMessage(BuildContext context, Object error) {
  final t = CoreLocalizations.of(context);
  if (error is! ApiException) return t.errUnknown;
  return switch (error.code) {
    ApiException.network => t.errNetwork,
    ApiException.sessionExpired => t.errSessionExpired,
    'invalid_phone' => t.errInvalidPhone,
    'too_many_requests' when error.retryAfterSeconds != null => t.errTooManyRequestsWait(error.retryAfterSeconds!),
    'too_many_requests' => t.errTooManyRequests,
    'sms_failed' => t.errSmsFailed,
    'invalid_code' => t.errInvalidCode,
    'code_expired' => t.errCodeExpired,
    'too_many_attempts' => t.errTooManyAttempts,
    'user_blocked' => t.errUserBlocked,
    'already_registered' => t.errAlreadyRegistered,
    'invalid_email' => t.errInvalidEmail,
    'invalid_name' => t.errInvalidName,
    'invalid_address' => t.errInvalidAddress,
    _ when error.status == 404 => t.errNotFound,
    _ => t.errUnknown,
  };
}
