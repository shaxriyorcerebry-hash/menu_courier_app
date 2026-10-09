part of 'auth_cubit.dart';

enum AuthStatus { unauthenticated, submitting, authenticated }

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.session,
    this.errorMessage,
  });

  final AuthStatus status;
  final AuthSession? session;
  final String? errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isSubmitting => status == AuthStatus.submitting;
  User? get user => session?.user;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    String? errorMessage,
  }) => AuthState(
    status: status ?? this.status,
    session: session ?? this.session,
    // `??` yo'q — xato keyingi state'da tozalanishi kerak
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, session, errorMessage];
}
