import 'package:menu_courier_app/core/error/exceptions.dart';
import 'package:menu_courier_app/features/auth/data/datasources/auth_data_source.dart';
import 'package:menu_courier_app/features/auth/data/models/user_model.dart';

/// Backend hali yo'q — akkauntlarni admin beradi, bu yerda qo'lda yozilgan.
/// Backend tayyor bo'lganda `AuthRemoteDataSource` (POST /auth/login) bilan almashadi.
class AuthMockDataSource implements AuthDataSource {
  const AuthMockDataSource({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  // Faqat demo uchun. `kitchen` — rol bloki ishlashini ko'rsatadi.
  static const Map<String, ({String password, Map<String, dynamic> user})>
  _accounts = {
    'courier': (
      password: 'courier123',
      user: {
        'id': 7,
        'username': 'courier',
        'full_name': 'Akmal Karimov',
        'role': 'courier',
      },
    ),
    'kitchen': (
      password: 'kitchen123',
      user: {
        'id': 3,
        'username': 'kitchen',
        'full_name': 'Oshxona',
        'role': 'kitchen',
      },
    ),
  };

  @override
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final account = _accounts[username];
    if (account == null || account.password != password) {
      throw const ServerException(401, 'Login yoki parol noto\'g\'ri.');
    }
    final user = account.user;
    return LoginResponseModel.fromJson({
      'access_token':
          'mock-${user['id']}-${DateTime.now().millisecondsSinceEpoch}',
      'user': user,
    });
  }
}
