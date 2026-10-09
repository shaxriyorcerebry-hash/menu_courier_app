import 'package:menu_courier_app/features/auth/domain/entities/user.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as int,
    username: json['username'] as String,
    fullName: json['full_name'] as String? ?? '',
    role: _role(json['role'] as String),
  );

  final int id;
  final String username;
  final String fullName;
  final UserRole role;

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'full_name': fullName,
    'role': role.name,
  };

  User toEntity() =>
      User(id: id, username: username, fullName: fullName, role: role);

  static UserRole _role(String value) => UserRole.values.firstWhere(
    (r) => r.name == value,
    orElse: () => throw FormatException('Noma\'lum role: $value'),
  );
}

/// `POST /auth/login` javobi: token + foydalanuvchi (roli bilan).
class LoginResponseModel {
  const LoginResponseModel({required this.accessToken, required this.user});

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        accessToken: json['access_token'] as String,
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      );

  final String accessToken;
  final UserModel user;

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'user': user.toJson(),
  };
}
