import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/network/end_points.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';

abstract class ProfileRepository {
  Future<ApiResult<bool>> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  });
}

class ProfileRepositoryImpl implements ProfileRepository {
  final ApiInterface _api;
  final SecureSessionManager _session;

  ProfileRepositoryImpl(this._api, this._session);

  @override
  Future<ApiResult<bool>> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    try {
      // Server-first update: only persist locally after server accepts
      await _api.put(
        EndPoints.updateMe,
        body: {
          'name': name,
          'email': email,
          if (phone.isNotEmpty) 'phone': phone,
        },
      );
      await _session.updateUserInfo(
        name: name,
        email: email,
        phone: phone,
        address: address,
      );
      return ApiResult.success(data: true);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }
}
