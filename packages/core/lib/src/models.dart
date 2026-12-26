/// Roles as the backend names them (JSON strings).
enum UserRole {
  buyer('Buyer'),
  seller('Seller'),
  sellerStaff('SellerStaff'),
  admin('Admin'),
  courier('Courier');

  const UserRole(this.wire);

  /// The name the API uses.
  final String wire;

  static UserRole? tryParse(Object? value) {
    for (final r in values) {
      if (r.wire == value) return r;
    }
    return null;
  }
}

class User {
  const User({required this.id, required this.phone, required this.roles, this.firstName, this.lastName, this.email});

  final String id;

  /// E.164, e.g. +996555123456.
  final String phone;
  final List<UserRole> roles;
  final String? firstName;
  final String? lastName;
  final String? email;

  /// "First Last", or null when neither is set.
  String? get fullName {
    final s = [firstName, lastName].whereType<String>().join(' ').trim();
    return s.isEmpty ? null : s;
  }

  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['id'] as String,
    phone: j['phone'] as String,
    roles: [for (final r in (j['roles'] as List? ?? const [])) ?UserRole.tryParse(r)],
    firstName: j['firstName'] as String?,
    lastName: j['lastName'] as String?,
    email: j['email'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'roles': [for (final r in roles) r.wire],
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
  };
}

class Tokens {
  const Tokens({
    required this.accessToken,
    required this.accessExpiresAt,
    required this.refreshToken,
    required this.refreshExpiresAt,
  });

  final String accessToken;
  final DateTime accessExpiresAt;
  final String refreshToken;
  final DateTime refreshExpiresAt;

  factory Tokens.fromJson(Map<String, dynamic> j) => Tokens(
    accessToken: j['accessToken'] as String,
    accessExpiresAt: DateTime.parse(j['accessTokenExpiresAt'] as String),
    refreshToken: j['refreshToken'] as String,
    refreshExpiresAt: DateTime.parse(j['refreshTokenExpiresAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'accessTokenExpiresAt': accessExpiresAt.toUtc().toIso8601String(),
    'refreshToken': refreshToken,
    'refreshTokenExpiresAt': refreshExpiresAt.toUtc().toIso8601String(),
  };
}

/// Response of login, sign-up and refresh.
class AuthResult {
  const AuthResult({required this.tokens, required this.user, this.isNewUser = false});

  final Tokens tokens;
  final User user;
  final bool isNewUser;

  factory AuthResult.fromJson(Map<String, dynamic> j) => AuthResult(
    tokens: Tokens.fromJson(j),
    user: User.fromJson(j['user'] as Map<String, dynamic>),
    isNewUser: j['isNewUser'] as bool? ?? false,
  );
}

/// An SMS code was sent.
class OtpSent {
  const OtpSent({required this.expiresInSeconds, required this.resendAfterSeconds});

  final int expiresInSeconds;
  final int resendAfterSeconds;

  factory OtpSent.fromJson(Map<String, dynamic> j) => OtpSent(
    expiresInSeconds: (j['expiresInSeconds'] as num).toInt(),
    resendAfterSeconds: (j['resendAfterSeconds'] as num).toInt(),
  );
}

class AddressLabel {
  const AddressLabel({required this.id, required this.code, required this.name});

  final String id;

  /// HOME, WORK or OTHER.
  final String code;
  final String name;

  factory AddressLabel.fromJson(Map<String, dynamic> j) =>
      AddressLabel(id: j['id'] as String, code: j['code'] as String, name: j['name'] as String);
}

class Address {
  const Address({
    required this.id,
    required this.addressLine,
    required this.isDefault,
    this.labelId,
    this.labelCode,
    this.customLabel,
    this.lat,
    this.lng,
    this.entranceComment,
  });

  final String id;
  final String? labelId;
  final String? labelCode;
  final String? customLabel;
  final String addressLine;
  final double? lat;
  final double? lng;
  final String? entranceComment;
  final bool isDefault;

  factory Address.fromJson(Map<String, dynamic> j) => Address(
    id: j['id'] as String,
    labelId: j['labelId'] as String?,
    labelCode: j['labelCode'] as String?,
    customLabel: j['customLabel'] as String?,
    addressLine: j['addressLine'] as String,
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    entranceComment: j['entranceComment'] as String?,
    isDefault: j['isDefault'] as bool? ?? false,
  );
}

/// Body of address create/update.
class AddressInput {
  const AddressInput({
    required this.addressLine,
    this.labelId,
    this.customLabel,
    this.lat,
    this.lng,
    this.entranceComment,
    this.isDefault = false,
  });

  final String addressLine;
  final String? labelId;
  final String? customLabel;
  final double? lat;
  final double? lng;
  final String? entranceComment;
  final bool isDefault;

  Map<String, dynamic> toJson() => {
    'labelId': labelId,
    'customLabel': customLabel,
    'addressLine': addressLine,
    'lat': lat,
    'lng': lng,
    'entranceComment': entranceComment,
    'isDefault': isDefault,
  };
}
