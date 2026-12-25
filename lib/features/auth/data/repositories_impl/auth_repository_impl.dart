import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/features/auth/data/data_source/auth_data_sources.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSources _authDataSources;
  final SecureSessionManager _sessionManager;

  AuthRepositoryImpl(this._authDataSources, this._sessionManager);

  @override
  Future<ApiResult<bool>> signIn(String email, String password) async {
    try {
      final response = await _authDataSources.signIn(
        email: email,
        password: password,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          final token = data['token']?.toString() ?? '';
          final user = data['user'];
          final name =
              user is Map<String, dynamic> ? user['name']?.toString() : null;
          final userEmail = user is Map<String, dynamic>
              ? user['email']?.toString()
              : email;
          if (token.isNotEmpty) {
            await _sessionManager.saveSession(
              token: token,
              name: name,
              email: userEmail,
            );
          }
        }
        return ApiResult.success(data: true);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${response.statusCode}',
          message: _extractMsg(response.data, 'Sign in failed. Please try again.'),
        ),
      );
    } on DioException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${e.response?.statusCode ?? 0}',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    } catch (_) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: 'Unexpected error occurred. Please try again.',
        ),
      );
    }
  }

  @override
  Future<ApiResult<bool>> signUp(SignUpRequest data) async {
    try {
      final response = await _authDataSources.signUp(data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = response.data;
        if (body is Map<String, dynamic>) {
          final token = body['token']?.toString() ?? '';
          final user = body['user'];
          final name = user is Map<String, dynamic>
              ? user['name']?.toString()
              : data.name;
          final userEmail = user is Map<String, dynamic>
              ? user['email']?.toString()
              : data.email;
          if (token.isNotEmpty) {
            await _sessionManager.saveSession(
              token: token,
              name: name,
              email: userEmail,
              phone: data.phone,
            );
          }
        }
        return ApiResult.success(data: true);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${response.statusCode}',
          message: _extractMsg(response.data, 'Registration failed.'),
        ),
      );
    } on DioException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${e.response?.statusCode ?? 0}',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    } catch (_) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: 'Unexpected error occurred. Please try again.',
        ),
      );
    }
  }

  @override
  Future<ApiResult<String>> forgotPassword(String email) async {
    try {
      final response = await _authDataSources.forgotPassword(email: email);
      if (response.statusCode == 200) {
        return ApiResult.success(
          data: _extractMsg(response.data, 'Reset code sent to your email'),
        );
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${response.statusCode}',
          message: _extractMsg(response.data, 'Failed to send reset code.'),
        ),
      );
    } on DioException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${e.response?.statusCode ?? 0}',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<bool>> verifyResetCode(String resetCode) async {
    try {
      final response =
          await _authDataSources.verifyResetCode(resetCode: resetCode);
      if (response.statusCode == 200) {
        return ApiResult.success(data: true);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${response.statusCode}',
          message: _extractMsg(response.data, 'Invalid or expired reset code.'),
        ),
      );
    } on DioException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${e.response?.statusCode ?? 0}',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<bool>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      final response = await _authDataSources.resetPassword(
        email: email,
        newPassword: newPassword,
      );
      if (response.statusCode == 200) {
        final body = response.data;
        if (body is Map<String, dynamic>) {
          final token = body['token']?.toString() ?? '';
          if (token.isNotEmpty) {
            await _sessionManager.saveSession(token: token, email: email);
          }
        }
        return ApiResult.success(data: true);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${response.statusCode}',
          message: _extractMsg(response.data, 'Failed to reset password.'),
        ),
      );
    } on DioException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${e.response?.statusCode ?? 0}',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<bool>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String rePassword,
  }) async {
    try {
      final response = await _authDataSources.changePassword(
        currentPassword: currentPassword,
        password: newPassword,
        rePassword: rePassword,
      );
      if (response.statusCode == 200) {
        final body = response.data;
        if (body is Map<String, dynamic>) {
          final token = body['token']?.toString() ?? '';
          if (token.isNotEmpty) {
            await _sessionManager.saveSession(token: token);
          }
        }
        return ApiResult.success(data: true);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${response.statusCode}',
          message: _extractMsg(response.data, 'Failed to update password.'),
        ),
      );
    } on DioException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${e.response?.statusCode ?? 0}',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  String _extractMsg(dynamic data, String fallback) {
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString();
    }
    return fallback;
  }
}
