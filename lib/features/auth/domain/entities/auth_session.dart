import 'package:equatable/equatable.dart';
import 'package:menu_courier_app/features/auth/domain/entities/user.dart';

final class AuthSession extends Equatable {
  const AuthSession({required this.token, required this.user});

  final String token;
  final User user;

  @override
  List<Object?> get props => [token, user];
}
