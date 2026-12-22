import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/repository/store_repository.dart';
import 'package:ecommerce_app/core/service/snackbar_service.dart';

class CartState {
  final bool isLoading;
  final bool isUpdating;
  final String? errorMessage;
  final CartModel cart;

  const CartState({
    this.isLoading = false,
    this.isUpdating = false,
    this.errorMessage,
    this.cart = const CartModel(
      cartId: '',
      numOfCartItems: 0,
      totalCartPrice: 0,
      products: [],
    ),
  });

  CartState copyWith({
    bool? isLoading,
    bool? isUpdating,
    String? errorMessage,
    CartModel? cart,
  }) {
    return CartState(
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: errorMessage,
      cart: cart ?? this.cart,
    );
  }
}

class CartCubit extends Cubit<CartState> {
  final StoreRepository _repository;

  CartCubit(this._repository) : super(const CartState());

  Future<void> loadCart() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.getCart();
    switch (result) {
      case SuccessRequest(data: final cart):
        emit(state.copyWith(isLoading: false, cart: cart));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Failed to load cart',
        ));
    }
  }

  Future<void> addToCart(String productId, {int quantity = 1}) async {
    emit(state.copyWith(isUpdating: true));
    final result = await _repository.addToCart(productId);
    switch (result) {
      case SuccessRequest(data: final msg):
        await loadCart();
        if (quantity > 1) {
          final existing = state.cart.products
              .where((item) => item.product.id == productId)
              .firstOrNull;
          if (existing != null) {
            await updateQuantity(productId, existing.count + quantity - 1);
          }
        }
        emit(state.copyWith(isUpdating: false));
        SnackBarService.showSuccessMessage(msg);
      case FailureRequest(exception: final ex):
        emit(state.copyWith(isUpdating: false));
        SnackBarService.showErrorMessage(
            ex.message ?? 'Failed to add product to cart');
    }
  }

  Future<void> updateQuantity(String productId, int newCount) async {
    if (newCount <= 0) {
      await removeItem(productId);
      return;
    }
    emit(state.copyWith(isUpdating: true));
    final result = await _repository.updateCartQuantity(productId, newCount);
    switch (result) {
      case SuccessRequest(data: final cart):
        emit(state.copyWith(isUpdating: false, cart: cart));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(isUpdating: false));
        SnackBarService.showErrorMessage(
            ex.message ?? 'Failed to update quantity');
    }
  }

  Future<void> removeItem(String productId) async {
    emit(state.copyWith(isUpdating: true));
    final result = await _repository.removeCartItem(productId);
    switch (result) {
      case SuccessRequest(data: final cart):
        emit(state.copyWith(isUpdating: false, cart: cart));
        SnackBarService.showSuccessMessage('Item removed from cart');
      case FailureRequest(exception: final ex):
        emit(state.copyWith(isUpdating: false));
        SnackBarService.showErrorMessage(
            ex.message ?? 'Failed to remove item');
    }
  }

  Future<void> clearCart() async {
    emit(state.copyWith(isUpdating: true));
    final result = await _repository.clearCart();
    switch (result) {
      case SuccessRequest():
        emit(const CartState());
        SnackBarService.showSuccessMessage('Cart cleared');
      case FailureRequest(exception: final ex):
        emit(state.copyWith(isUpdating: false));
        SnackBarService.showErrorMessage(
            ex.message ?? 'Failed to clear cart');
    }
  }

  Future<bool> checkoutCashOrder({
    required String details,
    required String phone,
    required String city,
  }) async {
    final cartId = state.cart.cartId;
    if (cartId.isEmpty) {
      SnackBarService.showWarningMessage('Your cart is empty');
      return false;
    }

    emit(state.copyWith(isUpdating: true));
    final result = await _repository.createCashOrder(
      cartId: cartId,
      details: details,
      phone: phone,
      city: city,
    );

    switch (result) {
      case SuccessRequest():
        emit(const CartState());
        SnackBarService.showSuccessMessage(
            'Order placed successfully! Thank you for shopping.');
        return true;
      case FailureRequest(exception: final ex):
        emit(state.copyWith(isUpdating: false));
        SnackBarService.showErrorMessage(
            ex.message ?? 'Failed to place order');
        return false;
    }
  }

  void reset() {
    emit(const CartState());
  }
}
