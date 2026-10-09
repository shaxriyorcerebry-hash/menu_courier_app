import 'package:menu_courier_app/core/utils/typedefs.dart';
import 'package:menu_courier_app/features/auth/domain/entities/auth_session.dart';

abstract interface class AuthRepository {
  /// Faqat `courier` roli o'tadi — boshqasi `RoleFailure`.
  ResultFuture<AuthSession> login({
    required String username,
    required String password,
  });

  Future<void> logout();
}
