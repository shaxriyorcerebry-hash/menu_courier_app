import 'package:flutter_test/flutter_test.dart';
import 'package:menu_courier_app/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:menu_courier_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:menu_courier_app/features/auth/domain/entities/user.dart';
import 'package:menu_courier_app/features/auth/presentation/cubit/auth_cubit.dart';

void main() {
  late AuthRepositoryImpl repository;
  late AuthCubit cubit;

  setUp(() {
    repository = AuthRepositoryImpl(
      const AuthMockDataSource(delay: Duration.zero),
    );
    cubit = AuthCubit(repository);
  });
  tearDown(() => cubit.close());

  test('kuryer kiradi — sessiya va rol saqlanadi', () async {
    await cubit.login(username: '  courier ', password: 'courier123');
    expect(cubit.state.isAuthenticated, isTrue);
    expect(cubit.state.user?.role, UserRole.courier);
    expect(cubit.state.session?.token, isNotEmpty);
    expect(repository.currentSession, cubit.state.session);
  });

  test('oshxona akkaunti — rol bloki, sessiya yo\'q', () async {
    await cubit.login(username: 'kitchen', password: 'kitchen123');
    expect(cubit.state.status, AuthStatus.unauthenticated);
    expect(cubit.state.errorMessage, 'Bu ilova faqat kuryerlar uchun.');
    expect(repository.currentSession, isNull);
  });

  test('noto\'g\'ri parol — AuthFailure xabari', () async {
    await cubit.login(username: 'courier', password: 'xato');
    expect(cubit.state.isAuthenticated, isFalse);
    expect(cubit.state.errorMessage, 'Login yoki parol noto\'g\'ri.');
  });

  test('yuborilayotganda: submitting, keyin authenticated', () async {
    final states = <AuthStatus>[];
    final sub = cubit.stream.listen((s) => states.add(s.status));
    await cubit.login(username: 'courier', password: 'courier123');
    // Stream hodisalari asinxron yetkaziladi
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();
    expect(states, [AuthStatus.submitting, AuthStatus.authenticated]);
  });

  test('logout — sessiya tozalanadi', () async {
    await cubit.login(username: 'courier', password: 'courier123');
    await cubit.logout();
    expect(cubit.state, const AuthState());
    expect(repository.currentSession, isNull);
  });
}
