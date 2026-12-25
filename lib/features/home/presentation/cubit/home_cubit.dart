import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:equatable/equatable.dart';

class HomeState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final List<CategoryModel> categories;
  final List<BrandModel> brands;
  final List<ProductModel> products;
  final List<ProductModel> recentlyViewed;

  const HomeState({
    this.isLoading = false,
    this.errorMessage,
    this.categories = const [],
    this.brands = const [],
    this.products = const [],
    this.recentlyViewed = const [],
  });

  HomeState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<CategoryModel>? categories,
    List<BrandModel>? brands,
    List<ProductModel>? products,
    List<ProductModel>? recentlyViewed,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      categories: categories ?? this.categories,
      brands: brands ?? this.brands,
      products: products ?? this.products,
      recentlyViewed: recentlyViewed ?? this.recentlyViewed,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        errorMessage,
        categories,
        brands,
        products,
        recentlyViewed,
      ];
}

class HomeCubit extends Cubit<HomeState> {
  final CatalogRepository _repository;

  HomeCubit(this._repository) : super(const HomeState());

  Future<void> loadHomeData() async {
    emit(state.copyWith(
      isLoading: true,
      errorMessage: null,
      recentlyViewed: _repository.getRecentlyViewed(),
    ));

    final results = await Future.wait([
      _repository.getCategories(),
      _repository.getBrands(),
      _repository.getProducts(
        page: 1,
        limit: 16,
        filter: const CatalogFilter(sort: '-sold'),
      ),
    ]);

    final catResult = results[0] as ApiResult<List<CategoryModel>>;
    final brandResult = results[1] as ApiResult<List<BrandModel>>;
    final prodResult = results[2] as ApiResult<PaginatedProducts>;

    var categories = state.categories;
    var brands = state.brands;
    var products = state.products;
    String? error;

    switch (catResult) {
      case SuccessRequest(data: final data):
        categories = data;
      case FailureRequest(exception: final ex):
        error = ex.message;
    }
    switch (brandResult) {
      case SuccessRequest(data: final data):
        brands = data;
      case FailureRequest(exception: final ex):
        error ??= ex.message;
    }
    switch (prodResult) {
      case SuccessRequest(data: final data):
        products = data.items;
      case FailureRequest(exception: final ex):
        error ??= ex.message;
    }

    if (isClosed) return;
    emit(state.copyWith(
      isLoading: false,
      categories: categories,
      brands: brands,
      products: products,
      recentlyViewed: _repository.getRecentlyViewed(),
      errorMessage: (categories.isEmpty && brands.isEmpty && products.isEmpty)
          ? (error ?? 'Failed to load store data')
          : null,
    ));
  }

  void refreshRecentlyViewed() {
    if (isClosed) return;
    emit(state.copyWith(recentlyViewed: _repository.getRecentlyViewed()));
  }
}
