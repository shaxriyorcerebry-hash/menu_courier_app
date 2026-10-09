import 'package:fpdart/fpdart.dart';
import 'package:menu_courier_app/core/error/failures.dart';
import 'package:menu_courier_app/core/utils/guard.dart';
import 'package:menu_courier_app/core/utils/typedefs.dart';
import 'package:menu_courier_app/features/auth/data/datasources/auth_data_source.dart';
import 'package:menu_courier_app/features/auth/domain/entities/auth_session.dart';
import 'package:menu_courier_app/features/auth/domain/entities/user.dart';
import 'package:menu_courier_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._source);

  final AuthDataSource _source;

  // TODO(ADR): HTTP klient tanlangach token flutter_secure_storage'ga
  // yoziladi (ilova qayta ochilganda sessiya tiklanadi). Hozir faqat xotirada.
  AuthSession? _session;

  AuthSession? get currentSession => _session;

  @override
  ResultFuture<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final result = await guard(
      () => _source.login(username: username, password: password),
    );
    return result.flatMap((response) {
      final user = response.user.toEntity();
      // Server istalgan xodimga token beradi — kuryer ilovasi o'zi cheklaydi
      if (user.role != UserRole.courier) {
        return const Left<Failure, AuthSession>(RoleFailure());
      }
      final session = AuthSession(token: response.accessToken, user: user);
      _session = session;
      return Right<Failure, AuthSession>(session);
    });
  }

  @override
  Future<void> logout() async => _session = null;
}
