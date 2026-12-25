import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/cart/data/models/cart_models.dart';

abstract class CartRepository {
  Future<ApiResult<CartModel>> getCart();
  Future<ApiResult<String>> addToCart(String productId);
  Future<ApiResult<CartModel>> updateCartQuantity(String productId, int count);
  Future<ApiResult<CartModel>> removeCartItem(String productId);
  Future<ApiResult<bool>> clearCart();
  Future<ApiResult<bool>> createCashOrder({
    required String cartId,
    required String details,
    required String phone,
    required String city,
  });
  Future<ApiResult<String>> createStripeCheckoutSession({
    required String cartId,
    required String details,
    required String phone,
    required String city,
  });
}
