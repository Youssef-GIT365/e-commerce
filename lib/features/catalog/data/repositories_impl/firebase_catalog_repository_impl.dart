import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/cache/cache_manager.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/firebase/firestore_seeder.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';

class FirebaseCatalogRepositoryImpl implements CatalogRepository {
  static const _categoriesCacheKey = 'fb_cache_categories_v1';
  static const _brandsCacheKey = 'fb_cache_brands_v1';
  static const _productsCacheKey = 'fb_cache_products_v1';

  final FirebaseFirestore _firestore;
  final CacheManager _cache;
  final FirestoreSeeder _seeder;
  bool _seededChecked = false;

  FirebaseCatalogRepositoryImpl(this._firestore, this._cache)
      : _seeder = FirestoreSeeder(_firestore);

  Future<void> _ensureSeeded() async {
    if (_seededChecked) return;
    _seededChecked = true;
    await _seeder.seedIfEmpty();
  }

  @override
  Future<ApiResult<List<CategoryModel>>> getCategories() async {
    try {
      await _ensureSeeded();
      final snap = await _firestore.collection('categories').get();
      final list = snap.docs
          .map((d) => CategoryModel.fromJson({...d.data(), '_id': d.id}))
          .toList();
      await _cache.writeJson(
        _categoriesCacheKey,
        list.map((c) => c.toJson()).toList(),
      );
      return ApiResult.success(data: list);
    } catch (e) {
      final cached = _cache.readJson(_categoriesCacheKey, ignoreExpiry: true);
      if (cached is List && cached.isNotEmpty) {
        return ApiResult.success(
          data: cached
              .whereType<Map>()
              .map((m) => CategoryModel.fromJson(Map<String, dynamic>.from(m)))
              .toList(),
        );
      }
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<List<SubCategoryModel>>> getSubCategories(
    String categoryId,
  ) async {
    try {
      await _ensureSeeded();
      final snap = await _firestore
          .collection('subcategories')
          .where('category', isEqualTo: categoryId)
          .get();
      final list = snap.docs
          .map((d) => SubCategoryModel.fromJson({...d.data(), '_id': d.id}))
          .toList();
      return ApiResult.success(data: list);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<List<BrandModel>>> getBrands() async {
    try {
      await _ensureSeeded();
      final snap = await _firestore.collection('brands').get();
      final list = snap.docs
          .map((d) => BrandModel.fromJson({...d.data(), '_id': d.id}))
          .toList();
      await _cache.writeJson(
        _brandsCacheKey,
        list.map((b) => b.toJson()).toList(),
      );
      return ApiResult.success(data: list);
    } catch (e) {
      final cached = _cache.readJson(_brandsCacheKey, ignoreExpiry: true);
      if (cached is List && cached.isNotEmpty) {
        return ApiResult.success(
          data: cached
              .whereType<Map>()
              .map((m) => BrandModel.fromJson(Map<String, dynamic>.from(m)))
              .toList(),
        );
      }
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<PaginatedProducts>> getProducts({
    int page = 1,
    int limit = 20,
    CatalogFilter filter = const CatalogFilter(),
  }) async {
    try {
      await _ensureSeeded();
      Query<Map<String, dynamic>> query = _firestore.collection('products');

      if (filter.categoryId != null && filter.categoryId!.isNotEmpty) {
        query = query.where('categoryId', isEqualTo: filter.categoryId);
      }
      if (filter.subCategoryId != null && filter.subCategoryId!.isNotEmpty) {
        query = query.where('subCategoryId', isEqualTo: filter.subCategoryId);
      }
      if (filter.brandId != null && filter.brandId!.isNotEmpty) {
        query = query.where('brandId', isEqualTo: filter.brandId);
      }

      final snap = await query.get();
      var list = snap.docs
          .map((d) => ProductModel.fromJson({...d.data(), '_id': d.id}))
          .toList();

      if (filter.minPrice != null) {
        list = list.where((p) => p.effectivePrice >= filter.minPrice!).toList();
      }
      if (filter.maxPrice != null) {
        list = list.where((p) => p.effectivePrice <= filter.maxPrice!).toList();
      }
      if (filter.searchQuery != null && filter.searchQuery!.trim().isNotEmpty) {
        final q = filter.searchQuery!.trim().toLowerCase();
        list = list.where((p) {
          return p.title.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              (p.brand?.name.toLowerCase().contains(q) ?? false) ||
              (p.category?.name.toLowerCase().contains(q) ?? false);
        }).toList();
      }

      switch (filter.sort) {
        case 'price':
          list.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
        case '-price':
          list.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
        case '-ratingsAverage':
          list.sort((a, b) => b.ratingsAverage.compareTo(a.ratingsAverage));
        case '-sold':
          list.sort((a, b) => b.sold.compareTo(a.sold));
      }

      if (page == 1 && list.isNotEmpty) {
        await _cache.writeJson(
          _productsCacheKey,
          list.map((p) => p.toJson()).toList(),
        );
      }

      final totalPages = (list.length / limit).ceil().clamp(1, 999);
      final start = (page - 1) * limit;
      final pageItems = start >= list.length
          ? <ProductModel>[]
          : list.skip(start).take(limit).toList();

      return ApiResult.success(
        data: PaginatedProducts(
          items: pageItems,
          currentPage: page,
          totalPages: totalPages,
        ),
      );
    } catch (e) {
      final cached = _cache.readJson(_productsCacheKey, ignoreExpiry: true);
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
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<ProductModel>> getProductById(String id) async {
    try {
      final doc = await _firestore.collection('products').doc(id).get();
      final data = doc.data();
      if (data == null) {
        return ApiResult.failure(
          exception:
              ServerFailure(statusCode: '404', message: 'Product not found'),
        );
      }
      return ApiResult.success(
        data: ProductModel.fromJson({...data, '_id': doc.id}),
      );
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  List<ProductModel> getRecentlyViewed() =>
      _cache.getRecentlyViewed().map(ProductModel.fromJson).toList();

  @override
  Future<void> recordRecentlyViewed(ProductModel product) =>
      _cache.addRecentlyViewed(product.toJson());

  @override
  List<String> getSearchHistory() => _cache.getSearchHistory();

  @override
  Future<void> saveSearchQuery(String query) => _cache.addSearchQuery(query);
}
