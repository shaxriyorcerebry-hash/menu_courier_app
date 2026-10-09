import 'package:menu_courier_app/features/auth/data/models/user_model.dart';

/// `POST /auth/login`. Xato — `ServerException` (401 va h.k.).
abstract interface class AuthDataSource {
  Future<LoginResponseModel> login({
    required String username,
    required String password,
  });
}
