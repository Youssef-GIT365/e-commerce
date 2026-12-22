import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/repository/store_repository.dart';

class HomeState {
  final bool isLoading;
  final String? errorMessage;
  final List<CategoryModel> categories;
  final List<BrandModel> brands;
  final List<ProductModel> products;

  const HomeState({
    this.isLoading = false,
    this.errorMessage,
    this.categories = const [],
    this.brands = const [],
    this.products = const [],
  });

  HomeState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<CategoryModel>? categories,
    List<BrandModel>? brands,
    List<ProductModel>? products,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      categories: categories ?? this.categories,
      brands: brands ?? this.brands,
      products: products ?? this.products,
    );
  }
}

class HomeCubit extends Cubit<HomeState> {
  final StoreRepository _repository;

  HomeCubit(this._repository) : super(const HomeState());

  Future<void> loadHomeData() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final results = await Future.wait([
      _repository.getCategories(),
      _repository.getBrands(),
      _repository.getProducts(sort: '-sold', limit: 20),
    ]);

    final catResult = results[0] as ApiResult<List<CategoryModel>>;
    final brandResult = results[1] as ApiResult<List<BrandModel>>;
    final prodResult = results[2] as ApiResult<List<ProductModel>>;

    List<CategoryModel> categories = state.categories;
    List<BrandModel> brands = state.brands;
    List<ProductModel> products = state.products;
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
        products = data;
      case FailureRequest(exception: final ex):
        error ??= ex.message;
    }

    emit(state.copyWith(
      isLoading: false,
      categories: categories,
      brands: brands,
      products: products,
      errorMessage: (categories.isEmpty && brands.isEmpty && products.isEmpty)
          ? (error ?? 'Failed to load store data')
          : null,
    ));
  }
}
