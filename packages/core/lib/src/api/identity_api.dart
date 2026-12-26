import '../models.dart';
import 'api_client.dart';

/// Device sent with each login, shown in the user's sessions.
class DeviceInfo {
  const DeviceInfo(this.id, this.name);

  final String id;
  final String? name;
}

/// /api/auth endpoints.
class AuthApi {
  AuthApi(this._api);

  final ApiClient _api;

  Future<OtpSent> requestCode(String phone) async => OtpSent.fromJson(
    await _api.post('/api/auth/otp/request', body: {'phone': phone}, auth: false) as Map<String, dynamic>,
  );

  /// Logs in. Throws ApiException with code user_not_found or role_not_registered when the user must sign up
  /// (the code stays valid for [register]).
  Future<AuthResult> verify(String phone, String code, UserRole role, DeviceInfo device) async => AuthResult.fromJson(
    await _api.post(
      '/api/auth/otp/verify',
      body: {'phone': phone, 'code': code, 'role': role.wire, 'deviceId': device.id, 'deviceName': device.name},
      auth: false,
    ) as Map<String, dynamic>,
  );

  Future<AuthResult> register({
    required String phone,
    required String code,
    required UserRole role,
    required DeviceInfo device,
    String? firstName,
    String? lastName,
    String? email,
  }) async => AuthResult.fromJson(
    await _api.post(
      '/api/auth/register',
      body: {
        'phone': phone,
        'code': code,
        'role': role.wire,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'deviceId': device.id,
        'deviceName': device.name,
      },
      auth: false,
    ) as Map<String, dynamic>,
  );

  Future<void> logout(String refreshToken) =>
      _api.post('/api/auth/logout', body: {'refreshToken': refreshToken}, auth: false);
}

/// /api/users/me endpoints.
class ProfileApi {
  ProfileApi(this._api);

  final ApiClient _api;

  Future<User> me() async => User.fromJson(await _api.get('/api/users/me') as Map<String, dynamic>);

  /// Replaces all three fields; null clears one.
  Future<User> update({String? firstName, String? lastName, String? email}) async => User.fromJson(
    await _api.patch('/api/users/me', body: {'firstName': firstName, 'lastName': lastName, 'email': email})
        as Map<String, dynamic>,
  );

  Future<List<AddressLabel>> addressLabels() async => [
    for (final j in await _api.get('/api/address-labels') as List) AddressLabel.fromJson(j as Map<String, dynamic>),
  ];

  /// The default address first.
  Future<List<Address>> addresses() async => [
    for (final j in await _api.get('/api/users/me/addresses') as List) Address.fromJson(j as Map<String, dynamic>),
  ];

  Future<Address> addAddress(AddressInput input) async =>
      Address.fromJson(await _api.post('/api/users/me/addresses', body: input.toJson()) as Map<String, dynamic>);

  Future<Address> updateAddress(String id, AddressInput input) async =>
      Address.fromJson(await _api.put('/api/users/me/addresses/$id', body: input.toJson()) as Map<String, dynamic>);

  Future<void> deleteAddress(String id) => _api.delete('/api/users/me/addresses/$id');
}
