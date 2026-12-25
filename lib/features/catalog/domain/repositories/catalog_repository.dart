import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';

abstract class CatalogRepository {
  Future<ApiResult<List<CategoryModel>>> getCategories();
  Future<ApiResult<List<SubCategoryModel>>> getSubCategories(String categoryId);
  Future<ApiResult<List<BrandModel>>> getBrands();
  Future<ApiResult<PaginatedProducts>> getProducts({
    int page = 1,
    int limit = 20,
    CatalogFilter filter = const CatalogFilter(),
  });
  Future<ApiResult<ProductModel>> getProductById(String id);
  List<ProductModel> getRecentlyViewed();
  Future<void> recordRecentlyViewed(ProductModel product);
  List<String> getSearchHistory();
  Future<void> saveSearchQuery(String query);
}
