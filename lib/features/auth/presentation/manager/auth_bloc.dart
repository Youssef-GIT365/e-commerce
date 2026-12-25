import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(AuthInitial()) {
    on<SignInEvent>(_onSignIn);
    on<SignUpEvent>(_onSignUp);
    on<ForgotPasswordEvent>(_onForgotPassword);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<ResetPasswordEvent>(_onResetPassword);
    on<ChangePasswordEvent>(_onChangePassword);
  }

  FutureOr<void> _onSignIn(SignInEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.signIn(event.email, event.password);
    switch (result) {
      case SuccessRequest():
        emit(const AuthSuccess());
      case FailureRequest(exception: final ex):
        emit(AuthError(ex.message ?? 'Sign in failed. Please try again.'));
    }
  }

  FutureOr<void> _onSignUp(SignUpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.signUp(event.request);
    switch (result) {
      case SuccessRequest():
        emit(const AuthSuccess());
      case FailureRequest(exception: final ex):
        emit(AuthError(ex.message ?? 'Registration failed. Please try again.'));
    }
  }

  FutureOr<void> _onForgotPassword(
    ForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.forgotPassword(event.email);
    switch (result) {
      case SuccessRequest(data: final msg):
        emit(ForgotPasswordCodeSent(email: event.email, message: msg));
      case FailureRequest(exception: final ex):
        emit(AuthError(ex.message ?? 'Failed to send reset code.'));
    }
  }

  FutureOr<void> _onVerifyOtp(
    VerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.verifyResetCode(event.resetCode);
    switch (result) {
      case SuccessRequest():
        emit(OtpVerifiedSuccess(email: event.email));
      case FailureRequest(exception: final ex):
        emit(AuthError(ex.message ?? 'Invalid verification code.'));
    }
  }

  FutureOr<void> _onResetPassword(
    ResetPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.resetPassword(
      email: event.email,
      newPassword: event.newPassword,
    );
    switch (result) {
      case SuccessRequest():
        emit(PasswordResetSuccess());
      case FailureRequest(exception: final ex):
        emit(AuthError(ex.message ?? 'Failed to reset password.'));
    }
  }

  FutureOr<void> _onChangePassword(
    ChangePasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.changePassword(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
      rePassword: event.rePassword,
    );
    switch (result) {
      case SuccessRequest():
        emit(PasswordChangedSuccess());
      case FailureRequest(exception: final ex):
        emit(AuthError(ex.message ?? 'Failed to change password.'));
    }
  }
}
