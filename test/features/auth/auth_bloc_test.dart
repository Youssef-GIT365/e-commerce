import 'package:bloc_test/bloc_test.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:ecommerce_app/features/auth/presentation/manager/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;

  setUpAll(() {
    registerFallbackValue(
      SignUpRequest(
        name: 'Test',
        email: 'test@example.com',
        password: 'Password1',
        phone: '01012345678',
      ),
    );
  });

  setUp(() {
    repo = MockAuthRepository();
  });

  group('AuthBloc', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthSuccess] on valid sign in',
      build: () {
        when(() => repo.signIn(any(), any()))
            .thenAnswer((_) async => ApiResult.success(data: true));
        return AuthBloc(authRepository: repo);
      },
      act: (bloc) => bloc.add(
        const SignInEvent(email: 'user@velora.app', password: 'Password1'),
      ),
      expect: () => [AuthLoading(), const AuthSuccess()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] on failed sign in',
      build: () {
        when(() => repo.signIn(any(), any())).thenAnswer(
          (_) async => ApiResult.failure(
            exception: ServerFailure(
              statusCode: '401',
              message: 'Invalid credentials',
            ),
          ),
        );
        return AuthBloc(authRepository: repo);
      },
      act: (bloc) => bloc.add(
        const SignInEvent(email: 'user@velora.app', password: 'wrong'),
      ),
      expect: () => [AuthLoading(), const AuthError('Invalid credentials')],
    );

    blocTest<AuthBloc, AuthState>(
      'handles forgot password -> OTP verification -> reset password flow',
      build: () {
        when(() => repo.forgotPassword(any()))
            .thenAnswer((_) async => ApiResult.success(data: 'Code sent'));
        when(() => repo.verifyResetCode(any()))
            .thenAnswer((_) async => ApiResult.success(data: true));
        when(() => repo.resetPassword(
              email: any(named: 'email'),
              newPassword: any(named: 'newPassword'),
            )).thenAnswer((_) async => ApiResult.success(data: true));
        return AuthBloc(authRepository: repo);
      },
      act: (bloc) async {
        bloc.add(const ForgotPasswordEvent(email: 'user@velora.app'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const VerifyOtpEvent(email: 'user@velora.app', resetCode: '123456'),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const ResetPasswordEvent(
            email: 'user@velora.app',
            newPassword: 'NewPassword1',
          ),
        );
      },
      expect: () => [
        AuthLoading(),
        const ForgotPasswordCodeSent(
          email: 'user@velora.app',
          message: 'Code sent',
        ),
        AuthLoading(),
        const OtpVerifiedSuccess(email: 'user@velora.app'),
        AuthLoading(),
        PasswordResetSuccess(),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, PasswordChangedSuccess] on changePassword',
      build: () {
        when(() => repo.changePassword(
              currentPassword: any(named: 'currentPassword'),
              newPassword: any(named: 'newPassword'),
              rePassword: any(named: 'rePassword'),
            )).thenAnswer((_) async => ApiResult.success(data: true));
        return AuthBloc(authRepository: repo);
      },
      act: (bloc) => bloc.add(
        const ChangePasswordEvent(
          currentPassword: 'OldPassword1',
          newPassword: 'NewPassword1',
          rePassword: 'NewPassword1',
        ),
      ),
      expect: () => [AuthLoading(), PasswordChangedSuccess()],
    );
  });
}
