part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class AuthSuccess extends AuthState {
  const AuthSuccess();
}

final class ForgotPasswordCodeSent extends AuthState {
  final String email;
  final String message;

  const ForgotPasswordCodeSent({required this.email, required this.message});

  @override
  List<Object?> get props => [email, message];
}

final class OtpVerifiedSuccess extends AuthState {
  final String email;

  const OtpVerifiedSuccess({required this.email});

  @override
  List<Object?> get props => [email];
}

final class PasswordResetSuccess extends AuthState {}

final class PasswordChangedSuccess extends AuthState {}

final class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
