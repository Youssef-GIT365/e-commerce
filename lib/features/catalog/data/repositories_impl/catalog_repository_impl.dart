import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/cache/cache_manager.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/network/end_points.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  static const _categoriesCacheKey = 'cache_categories_v1';
  static const _brandsCacheKey = 'cache_brands_v1';
  static const _homeProductsCacheKey = 'cache_products_home_v1';

  final ApiInterface _api;
  final CacheManager _cache;

  CatalogRepositoryImpl(this._api, this._cache);

  @override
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
      await _cache.writeJson(
        _categoriesCacheKey,
        list.map((c) => c.toJson()).toList(),
      );
      return ApiResult.success(data: list);
    } catch (e) {
      final cached = _cache.readJson(_categoriesCacheKey, ignoreExpiry: true);
      if (cached is List && cached.isNotEmpty) {
        final list = cached
            .whereType<Map>()
            .map((m) => CategoryModel.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        return ApiResult.success(data: list);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<List<SubCategoryModel>>> getSubCategories(
    String categoryId,
  ) async {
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

  @override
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
      await _cache.writeJson(
        _brandsCacheKey,
        list.map((b) => b.toJson()).toList(),
      );
      return ApiResult.success(data: list);
    } catch (e) {
      final cached = _cache.readJson(_brandsCacheKey, ignoreExpiry: true);
      if (cached is List && cached.isNotEmpty) {
        final list = cached
            .whereType<Map>()
            .map((m) => BrandModel.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        return ApiResult.success(data: list);
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<PaginatedProducts>> getProducts({
    int page = 1,
    int limit = 20,
    CatalogFilter filter = const CatalogFilter(),
  }) async {
    final isDefaultFirstPage = page == 1 &&
        (filter.categoryId == null || filter.categoryId!.isEmpty) &&
        (filter.subCategoryId == null || filter.subCategoryId!.isEmpty) &&
        (filter.brandId == null || filter.brandId!.isEmpty) &&
        (filter.searchQuery == null || filter.searchQuery!.trim().isEmpty) &&
        filter.minPrice == null &&
        filter.maxPrice == null;

    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (filter.categoryId != null && filter.categoryId!.isNotEmpty) {
        params['category[in]'] = filter.categoryId;
      }
      if (filter.subCategoryId != null && filter.subCategoryId!.isNotEmpty) {
        params['subcategory[in]'] = filter.subCategoryId;
      }
      if (filter.brandId != null && filter.brandId!.isNotEmpty) {
        params['brand'] = filter.brandId;
      }
      if (filter.sort != null && filter.sort!.isNotEmpty) {
        params['sort'] = filter.sort;
      }
      if (filter.minPrice != null) {
        params['price[gte]'] = filter.minPrice!.round();
      }
      if (filter.maxPrice != null) {
        params['price[lte]'] = filter.maxPrice!.round();
      }
      if (filter.searchQuery != null && filter.searchQuery!.trim().isNotEmpty) {
        params['keyword'] = filter.searchQuery!.trim();
      }

      final Response response = await _api.get(
        EndPoints.products,
        queryParameters: params,
      );
      final body = response.data;
      final raw = body is Map<String, dynamic> ? body['data'] : null;
      final metadata = body is Map<String, dynamic> ? body['metadata'] : null;

      final currentPage = metadata is Map<String, dynamic>
          ? (metadata['currentPage'] as num?)?.toInt() ?? page
          : page;
      final totalPages = metadata is Map<String, dynamic>
          ? (metadata['numberOfPages'] as num?)?.toInt() ?? 1
          : 1;

      var list = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(ProductModel.fromJson)
              .toList()
          : <ProductModel>[];

      // Graceful fallback filter if backend ignores `keyword` on some routes
      if (filter.searchQuery != null &&
          filter.searchQuery!.trim().isNotEmpty &&
          list.isNotEmpty) {
        final q = filter.searchQuery!.trim().toLowerCase();
        final matched = list.where((p) {
          return p.title.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              (p.brand?.name.toLowerCase().contains(q) ?? false) ||
              (p.category?.name.toLowerCase().contains(q) ?? false);
        }).toList();
        if (matched.isNotEmpty) list = matched;
      }

      if (isDefaultFirstPage && list.isNotEmpty) {
        await _cache.writeJson(
          _homeProductsCacheKey,
          list.map((p) => p.toJson()).toList(),
        );
      }

      return ApiResult.success(
        data: PaginatedProducts(
          items: list,
          currentPage: currentPage,
          totalPages: totalPages,
        ),
      );
    } catch (e) {
      if (isDefaultFirstPage) {
        final cached =
            _cache.readJson(_homeProductsCacheKey, ignoreExpiry: true);
        if (cached is List && cached.isNotEmpty) {
          final list = cached
              .whereType<Map>()
              .map((m) => ProductModel.fromJson(Map<String, dynamic>.from(m)))
              .toList();
          return ApiResult.success(
            data: PaginatedProducts(
              items: list,
              currentPage: 1,
              totalPages: 1,
              fromCache: true,
            ),
          );
        }
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<ProductModel>> getProductById(String id) async {
    try {
      final Response response = await _api.get(EndPoints.productById(id));
      final data = response.data['data'];
      if (data is Map<String, dynamic>) {
        return ApiResult.success(data: ProductModel.fromJson(data));
      }
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '404',
          message: 'Product not found',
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
  List<ProductModel> getRecentlyViewed() {
    return _cache.getRecentlyViewed().map(ProductModel.fromJson).toList();
  }

  @override
  Future<void> recordRecentlyViewed(ProductModel product) {
    return _cache.addRecentlyViewed(product.toJson());
  }

  @override
  List<String> getSearchHistory() => _cache.getSearchHistory();

  @override
  Future<void> saveSearchQuery(String query) => _cache.addSearchQuery(query);
}
