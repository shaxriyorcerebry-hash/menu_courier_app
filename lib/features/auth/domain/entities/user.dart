import 'package:equatable/equatable.dart';

/// Kontrakt `role` enum'i — hamma klientda bir xil.
enum UserRole { customer, kitchen, courier, cashier, admin }

final class User extends Equatable {
  const User({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
  });

  final int id;
  final String username;
  final String fullName;
  final UserRole role;

  @override
  List<Object?> get props => [id, username, fullName, role];
}
