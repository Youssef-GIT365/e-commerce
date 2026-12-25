import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/network/end_points.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/wishlist/domain/repositories/wishlist_repository.dart';

class WishlistRepositoryImpl implements WishlistRepository {
  final ApiInterface _api;

  WishlistRepositoryImpl(this._api);

  @override
  Future<ApiResult<List<ProductModel>>> getWishlist() async {
    try {
      final Response response = await _api.get(EndPoints.wishlist);
      final raw = response.data['data'];
      final list = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(ProductModel.fromJson)
              .toList()
          : <ProductModel>[];
      return ApiResult.success(data: list);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<String>> addToWishlist(String productId) async {
    try {
      final Response response = await _api.post(
        EndPoints.wishlist,
        body: {'productId': productId},
      );
      final msg = response.data is Map<String, dynamic>
          ? (response.data['message']?.toString() ?? 'Added to wishlist')
          : 'Added to wishlist';
      return ApiResult.success(data: msg);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<String>> removeFromWishlist(String productId) async {
    try {
      final Response response =
          await _api.delete(EndPoints.wishlistItem(productId));
      final msg = response.data is Map<String, dynamic>
          ? (response.data['message']?.toString() ?? 'Removed from wishlist')
          : 'Removed from wishlist';
      return ApiResult.success(data: msg);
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
