import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repositories.dart';
import 'package:ecommerce_app/features/auth/domain/ues_cases/sign_inuse_cases.dart';
import 'package:ecommerce_app/features/auth/domain/ues_cases/sign_up_use_case.dart';
import 'package:equatable/equatable.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInUseCase _signInUseCase;
  final SignUpUseCase _signUpUseCase;
  final AuthRepositories _authRepositories;

  AuthBloc({
    required SignInUseCase signInUseCase,
    required SignUpUseCase signUpUseCase,
    required AuthRepositories authRepositories,
  })  : _signInUseCase = signInUseCase,
        _signUpUseCase = signUpUseCase,
        _authRepositories = authRepositories,
        super(AuthInitial()) {
    on<SignInEvent>(_onSignInEvent);
    on<SignUpEvent>(_onSignUpEvent);
    on<ForgotPasswordEvent>(_onForgotPasswordEvent);
  }

  FutureOr<void> _onSignInEvent(
    SignInEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(LoadingState());

    final result = await _signInUseCase.execute(
      event.email,
      event.password,
    );

    switch (result) {
      case SuccessRequest():
        emit(SuccessState());
      case FailureRequest():
        emit(
          ErrorState(
            errorMessage:
                result.exception.message ?? "Sign in failed. Please try again.",
          ),
        );
    }
  }

  FutureOr<void> _onSignUpEvent(
    SignUpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(LoadingState());

    final result = await _signUpUseCase.execute(event._signUpRequest);

    switch (result) {
      case SuccessRequest():
        emit(SuccessState());
      case FailureRequest(exception: final failure):
        emit(
          ErrorState(
            errorMessage: failure.message ?? "Something went wrong",
          ),
        );
    }
  }

  FutureOr<void> _onForgotPasswordEvent(
    ForgotPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(LoadingState());

    final result = await _authRepositories.forgotPassword(event.email);

    switch (result) {
      case SuccessRequest(data: final message):
        emit(ForgotPasswordSuccessState(message: message));
      case FailureRequest(exception: final failure):
        emit(
          ErrorState(
            errorMessage: failure.message ?? "Failed to send reset code",
          ),
        );
    }
  }
}
