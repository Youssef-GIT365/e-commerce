import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:equatable/equatable.dart';

class ProductDetailsState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final ProductModel? product;
  final List<ProductModel> similarProducts;

  const ProductDetailsState({
    this.isLoading = false,
    this.errorMessage,
    this.product,
    this.similarProducts = const [],
  });

  ProductDetailsState copyWith({
    bool? isLoading,
    String? errorMessage,
    ProductModel? product,
    List<ProductModel>? similarProducts,
  }) {
    return ProductDetailsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      product: product ?? this.product,
      similarProducts: similarProducts ?? this.similarProducts,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, product, similarProducts];
}

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  final CatalogRepository _repository;

  ProductDetailsCubit(this._repository) : super(const ProductDetailsState());

  Future<void> loadProduct({
    required String productId,
    ProductModel? initialProduct,
  }) async {
    if (initialProduct != null) {
      emit(state.copyWith(product: initialProduct, isLoading: false));
      await _repository.recordRecentlyViewed(initialProduct);
      await _loadSimilar(initialProduct);
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.getProductById(productId);
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final product):
        emit(state.copyWith(isLoading: false, product: product));
        await _repository.recordRecentlyViewed(product);
        await _loadSimilar(product);
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Product not found',
        ));
    }
  }

  Future<void> _loadSimilar(ProductModel product) async {
    final categoryId = product.category?.id;
    if (categoryId == null || categoryId.isEmpty) return;

    final result = await _repository.getProducts(
      page: 1,
      limit: 8,
      filter: CatalogFilter(categoryId: categoryId),
    );
    if (isClosed) return;

    if (result is SuccessRequest<PaginatedProducts>) {
      final similar =
          result.data.items.where((p) => p.id != product.id).take(6).toList();
      emit(state.copyWith(similarProducts: similar));
    }
  }
}
