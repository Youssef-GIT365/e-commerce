import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/repository/store_repository.dart';
import 'package:ecommerce_app/core/service/snackbar_service.dart';

class WishlistState {
  final bool isLoading;
  final String? errorMessage;
  final List<ProductModel> items;
  final Set<String> wishlistIds;

  const WishlistState({
    this.isLoading = false,
    this.errorMessage,
    this.items = const [],
    this.wishlistIds = const {},
  });

  bool isFavourite(String productId) => wishlistIds.contains(productId);

  WishlistState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<ProductModel>? items,
    Set<String>? wishlistIds,
  }) {
    return WishlistState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      items: items ?? this.items,
      wishlistIds: wishlistIds ?? this.wishlistIds,
    );
  }
}

class WishlistCubit extends Cubit<WishlistState> {
  final StoreRepository _repository;

  WishlistCubit(this._repository) : super(const WishlistState());

  Future<void> loadWishlist() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.getWishlist();
    switch (result) {
      case SuccessRequest(data: final products):
        emit(state.copyWith(
          isLoading: false,
          items: products,
          wishlistIds: products.map((p) => p.id).toSet(),
        ));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Failed to load wishlist',
        ));
    }
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final currentlyFav = state.isFavourite(product.id);
    final updatedIds = Set<String>.from(state.wishlistIds);
    final updatedItems = List<ProductModel>.from(state.items);

    if (currentlyFav) {
      updatedIds.remove(product.id);
      updatedItems.removeWhere((p) => p.id == product.id);
    } else {
      updatedIds.add(product.id);
      if (!updatedItems.any((p) => p.id == product.id)) {
        updatedItems.insert(0, product);
      }
    }

    emit(state.copyWith(items: updatedItems, wishlistIds: updatedIds));

    final result = currentlyFav
        ? await _repository.removeFromWishlist(product.id)
        : await _repository.addToWishlist(product.id);

    switch (result) {
      case SuccessRequest(data: final msg):
        SnackBarService.showSuccessMessage(msg);
      case FailureRequest(exception: final ex):
        SnackBarService.showErrorMessage(
            ex.message ?? 'Could not update wishlist');
        await loadWishlist();
    }
  }

  void reset() {
    emit(const WishlistState());
  }
}
