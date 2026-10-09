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

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && session != null;
  bool get isSubmitting => status == AuthStatus.submitting;

  @override
  List<Object?> get props => [status, session, errorMessage];
}
