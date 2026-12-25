import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';

abstract class WishlistRepository {
  Future<ApiResult<List<ProductModel>>> getWishlist();
  Future<ApiResult<String>> addToWishlist(String productId);
  Future<ApiResult<String>> removeFromWishlist(String productId);
}
