import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:menu_courier_app/features/auth/domain/entities/auth_session.dart';
import 'package:menu_courier_app/features/auth/domain/entities/user.dart';
import 'package:menu_courier_app/features/auth/domain/repositories/auth_repository.dart';

part 'auth_state.dart';

/// Global sessiya — router redirect shu cubit'ga qaraydi.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (state.isSubmitting || state.isAuthenticated) return;
    emit(state.copyWith(status: AuthStatus.submitting));
    final result = await _repository.login(
      username: username.trim(),
      password: password,
    );
    if (isClosed) return;
    result.match(
      (failure) => emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: failure.message,
        ),
      ),
      (session) =>
          emit(AuthState(status: AuthStatus.authenticated, session: session)),
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    if (isClosed) return;
    emit(const AuthState());
  }
}
