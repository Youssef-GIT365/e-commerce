import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/repository/store_repository.dart';

class ProductsState {
  final bool isLoading;
  final String? errorMessage;
  final List<ProductModel> products;

  const ProductsState({
    this.isLoading = false,
    this.errorMessage,
    this.products = const [],
  });

  ProductsState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<ProductModel>? products,
  }) {
    return ProductsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      products: products ?? this.products,
    );
  }
}

class ProductsCubit extends Cubit<ProductsState> {
  final StoreRepository _repository;

  ProductsCubit(this._repository) : super(const ProductsState());

  Future<void> loadProducts({
    String? categoryId,
    String? brandId,
    String? searchQuery,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.getProducts(
      categoryId: categoryId,
      brandId: brandId,
      searchQuery: searchQuery,
    );

    switch (result) {
      case SuccessRequest(data: final products):
        emit(state.copyWith(
          isLoading: false,
          products: products,
        ));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Failed to load products',
        ));
    }
  }
}
