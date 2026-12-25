import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:equatable/equatable.dart';

class WishlistState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final String? feedbackMessage;
  final List<ProductModel> items;
  final Set<String> wishlistIds;

  const WishlistState({
    this.isLoading = false,
    this.errorMessage,
    this.feedbackMessage,
    this.items = const [],
    this.wishlistIds = const {},
  });

  bool isFavourite(String productId) => wishlistIds.contains(productId);

  WishlistState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? feedbackMessage,
    List<ProductModel>? items,
    Set<String>? wishlistIds,
  }) {
    return WishlistState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      feedbackMessage: feedbackMessage,
      items: items ?? this.items,
      wishlistIds: wishlistIds ?? this.wishlistIds,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        errorMessage,
        feedbackMessage,
        items,
        wishlistIds,
      ];
}

class WishlistCubit extends Cubit<WishlistState> {
  final WishlistRepository _repository;

  WishlistCubit(this._repository) : super(const WishlistState());

  Future<void> loadWishlist() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.getWishlist();
    if (isClosed) return;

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
    final previousItems = List<ProductModel>.from(state.items);
    final previousIds = Set<String>.from(state.wishlistIds);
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
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final msg):
        emit(state.copyWith(feedbackMessage: msg));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          items: previousItems,
          wishlistIds: previousIds,
          errorMessage: ex.message ?? 'Could not update wishlist',
        ));
    }
  }

  void reset() => emit(const WishlistState());
}
