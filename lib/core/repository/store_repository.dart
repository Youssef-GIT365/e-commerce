import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/network/end_points.dart';

class StoreRepository {
  final DioApiClient _api;

  StoreRepository(this._api);

  Future<ApiResult<List<CategoryModel>>> getCategories() async {
    try {
      final Response response = await _api.get(EndPoints.categories);
      final raw = response.data['data'];
      final list = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(CategoryModel.fromJson)
              .toList()
          : <CategoryModel>[];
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

  Future<ApiResult<List<SubCategoryModel>>> getSubCategories(
      String categoryId) async {
    try {
      final Response response =
          await _api.get(EndPoints.subCategoriesForCategory(categoryId));
      final raw = response.data['data'];
      final list = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(SubCategoryModel.fromJson)
              .toList()
          : <SubCategoryModel>[];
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

  Future<ApiResult<List<BrandModel>>> getBrands() async {
    try {
      final Response response = await _api.get(EndPoints.brands);
      final raw = response.data['data'];
      final list = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(BrandModel.fromJson)
              .toList()
          : <BrandModel>[];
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

  Future<ApiResult<List<ProductModel>>> getProducts({
    String? categoryId,
    String? brandId,
    String? searchQuery,
    String? sort,
    int? limit,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (categoryId != null && categoryId.isNotEmpty) {
        params['category[in]'] = categoryId;
      }
      if (brandId != null && brandId.isNotEmpty) {
        params['brand'] = brandId;
      }
      if (sort != null && sort.isNotEmpty) {
        params['sort'] = sort;
      }
      if (limit != null) {
        params['limit'] = limit;
      }

      final Response response = await _api.get(
        EndPoints.products,
        queryParameters: params.isEmpty ? null : params,
      );
      final raw = response.data['data'];
      var list = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(ProductModel.fromJson)
              .toList()
          : <ProductModel>[];

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        list = list.where((p) {
          return p.title.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              (p.category?.name.toLowerCase().contains(q) ?? false) ||
              (p.brand?.name.toLowerCase().contains(q) ?? false);
        }).toList();
      }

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

  // Wishlist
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

  // Cart
  Future<ApiResult<CartModel>> getCart() async {
    try {
      final Response response = await _api.get(EndPoints.cart);
      final body = response.data;
      if (body is Map<String, dynamic>) {
        return ApiResult.success(data: CartModel.fromJson(body));
      }
      return ApiResult.success(
        data: const CartModel(
          cartId: '',
          numOfCartItems: 0,
          totalCartPrice: 0,
          products: [],
        ),
      );
    } on DioException catch (e) {
      // Route API returns 404 when the user has no active cart yet
      if (e.response?.statusCode == 404) {
        return ApiResult.success(
          data: const CartModel(
            cartId: '',
            numOfCartItems: 0,
            totalCartPrice: 0,
            products: [],
          ),
        );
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

  Future<ApiResult<CartModel>> updateCartQuantity(
      String productId, int count) async {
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

  Future<ApiResult<bool>> updateUserProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    try {
      await _api.put(
        EndPoints.updateMe,
        body: {
          'name': name,
          'email': email,
          'phone': phone,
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
}
