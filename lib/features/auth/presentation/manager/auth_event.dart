part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class SignInEvent extends AuthEvent {
  final String email;
  final String password;

  const SignInEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignUpEvent extends AuthEvent {
  final SignUpRequest request;

  const SignUpEvent(this.request);

  @override
  List<Object?> get props => [request.email, request.name, request.phone];
}

class ForgotPasswordEvent extends AuthEvent {
  final String email;

  const ForgotPasswordEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class VerifyOtpEvent extends AuthEvent {
  final String email;
  final String resetCode;

  const VerifyOtpEvent({required this.email, required this.resetCode});

  @override
  List<Object?> get props => [email, resetCode];
}

class ResetPasswordEvent extends AuthEvent {
  final String email;
  final String newPassword;

  const ResetPasswordEvent({required this.email, required this.newPassword});

  @override
  List<Object?> get props => [email, newPassword];
}

class ChangePasswordEvent extends AuthEvent {
  final String currentPassword;
  final String newPassword;
  final String rePassword;

  const ChangePasswordEvent({
    required this.currentPassword,
    required this.newPassword,
    required this.rePassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword, rePassword];
}
