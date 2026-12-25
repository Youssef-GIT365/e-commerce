import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/network/end_points.dart';
import 'package:ecommerce_app/features/cart/data/models/cart_models.dart';
import 'package:ecommerce_app/features/cart/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final ApiInterface _api;

  CartRepositoryImpl(this._api);

  @override
  Future<ApiResult<CartModel>> getCart() async {
    try {
      final Response response = await _api.get(EndPoints.cart);
      final body = response.data;
      if (body is Map<String, dynamic>) {
        return ApiResult.success(data: CartModel.fromJson(body));
      }
      return ApiResult.success(data: const CartModel());
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return ApiResult.success(data: const CartModel());
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '${e.response?.statusCode ?? 0}',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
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
  Future<ApiResult<String>> addToCart(String productId) async {
    try {
      final Response response = await _api.post(
        EndPoints.cart,
        body: {'productId': productId},
      );
      final msg = response.data is Map<String, dynamic>
          ? (response.data['message']?.toString() ?? 'Added to cart')
          : 'Added to cart';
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
  Future<ApiResult<CartModel>> updateCartQuantity(
    String productId,
    int count,
  ) async {
    try {
      final Response response = await _api.put(
        EndPoints.cartItem(productId),
        body: {'count': count.toString()},
      );
      return ApiResult.success(
        data: CartModel.fromJson(response.data as Map<String, dynamic>),
      );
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
  Future<ApiResult<CartModel>> removeCartItem(String productId) async {
    try {
      final Response response =
          await _api.delete(EndPoints.cartItem(productId));
      return ApiResult.success(
        data: CartModel.fromJson(response.data as Map<String, dynamic>),
      );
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
  Future<ApiResult<bool>> clearCart() async {
    try {
      await _api.delete(EndPoints.cart);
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

  @override
  Future<ApiResult<bool>> createCashOrder({
    required String cartId,
    required String details,
    required String phone,
    required String city,
  }) async {
    try {
      await _api.post(
        EndPoints.cashOrder(cartId),
        body: {
          'shippingAddress': {
            'details': details,
            'phone': phone,
            'city': city,
          },
        },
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

  @override
  Future<ApiResult<String>> createStripeCheckoutSession({
    required String cartId,
    required String details,
    required String phone,
    required String city,
  }) async {
    try {
      final Response response = await _api.post(
        EndPoints.checkoutSession(cartId),
        queryParameters: {'url': 'https://velora.app'},
        body: {
          'shippingAddress': {
            'details': details,
            'phone': phone,
            'city': city,
          },
        },
      );
      final session = response.data is Map<String, dynamic>
          ? response.data['session']
          : null;
      final url =
          session is Map<String, dynamic> ? session['url']?.toString() : null;
      if (url != null && url.isNotEmpty) {
        return ApiResult.success(data: url);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '500',
          message: 'Could not start Stripe checkout session.',
        ),
      );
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
