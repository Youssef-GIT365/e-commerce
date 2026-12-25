import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/cart/data/models/cart_models.dart';
import 'package:ecommerce_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:equatable/equatable.dart';

enum CartFeedbackType { info, success, error, removedWithUndo }

class CartFeedback extends Equatable {
  final CartFeedbackType type;
  final String message;
  final String? undoProductId;
  final int? undoCount;
  final int id;

  const CartFeedback({
    required this.type,
    required this.message,
    required this.id,
    this.undoProductId,
    this.undoCount,
  });

  @override
  List<Object?> get props => [type, message, undoProductId, undoCount, id];
}

class CartState extends Equatable {
  static const double freeShippingThreshold = 1500.0;

  final bool isLoading;
  final bool isUpdating;
  final String? errorMessage;
  final CartModel cart;
  final CartFeedback? feedback;

  const CartState({
    this.isLoading = false,
    this.isUpdating = false,
    this.errorMessage,
    this.cart = const CartModel(),
    this.feedback,
  });

  double get freeShippingProgress =>
      (cart.totalCartPrice / freeShippingThreshold).clamp(0.0, 1.0);

  double get remainingForFreeShipping =>
      (freeShippingThreshold - cart.totalCartPrice).clamp(0.0, double.infinity);

  bool get hasFreeShipping => cart.totalCartPrice >= freeShippingThreshold;

  CartState copyWith({
    bool? isLoading,
    bool? isUpdating,
    String? errorMessage,
    CartModel? cart,
    CartFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return CartState(
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: errorMessage,
      cart: cart ?? this.cart,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isUpdating,
        errorMessage,
        cart,
        feedback,
      ];
}

class CartCubit extends Cubit<CartState> {
  final CartRepository _repository;
  int _feedbackSeq = 0;

  CartCubit(this._repository) : super(const CartState());

  CartFeedback _fb(
    CartFeedbackType type,
    String message, {
    String? undoProductId,
    int? undoCount,
  }) =>
      CartFeedback(
        type: type,
        message: message,
        id: ++_feedbackSeq,
        undoProductId: undoProductId,
        undoCount: undoCount,
      );

  Future<void> loadCart() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.getCart();
    if (isClosed) return;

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
    emit(state.copyWith(isUpdating: true, clearFeedback: true));
    final result = await _repository.addToCart(productId);
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final msg):
        await loadCart();
        if (quantity > 1 && !isClosed) {
          final existing = state.cart.products
              .where((item) => item.product.id == productId)
              .firstOrNull;
          if (existing != null) {
            final targetCount = existing.count + quantity - 1;
            final updated =
                await _repository.updateCartQuantity(productId, targetCount);
            if (updated is SuccessRequest<CartModel> && !isClosed) {
              emit(state.copyWith(cart: updated.data));
            }
          }
        }
        if (!isClosed) {
          emit(state.copyWith(
            isUpdating: false,
            feedback: _fb(CartFeedbackType.success, msg),
          ));
        }
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isUpdating: false,
          feedback: _fb(
            CartFeedbackType.error,
            ex.message ?? 'Failed to add product to cart',
          ),
        ));
    }
  }

  Future<void> updateQuantity(String productId, int newCount) async {
    if (newCount <= 0) {
      await removeItem(productId);
      return;
    }
    emit(state.copyWith(isUpdating: true, clearFeedback: true));
    final result = await _repository.updateCartQuantity(productId, newCount);
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final cart):
        emit(state.copyWith(isUpdating: false, cart: cart));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isUpdating: false,
          feedback: _fb(
            CartFeedbackType.error,
            ex.message ?? 'Failed to update quantity',
          ),
        ));
    }
  }

  Future<void> removeItem(String productId) async {
    final existing = state.cart.products
        .where((item) => item.product.id == productId)
        .firstOrNull;
    final previousCount = existing?.count ?? 1;

    emit(state.copyWith(isUpdating: true, clearFeedback: true));
    final result = await _repository.removeCartItem(productId);
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final cart):
        emit(state.copyWith(
          isUpdating: false,
          cart: cart,
          feedback: _fb(
            CartFeedbackType.removedWithUndo,
            'Item removed from cart',
            undoProductId: productId,
            undoCount: previousCount,
          ),
        ));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isUpdating: false,
          feedback: _fb(
            CartFeedbackType.error,
            ex.message ?? 'Failed to remove item',
          ),
        ));
    }
  }

  Future<void> clearCart() async {
    emit(state.copyWith(isUpdating: true, clearFeedback: true));
    final result = await _repository.clearCart();
    if (isClosed) return;

    switch (result) {
      case SuccessRequest():
        emit(CartState(
          feedback: _fb(CartFeedbackType.success, 'Cart cleared'),
        ));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isUpdating: false,
          feedback: _fb(
            CartFeedbackType.error,
            ex.message ?? 'Failed to clear cart',
          ),
        ));
    }
  }

  Future<bool> checkoutCashOrder({
    required String details,
    required String phone,
    required String city,
  }) async {
    final cartId = state.cart.cartId;
    if (cartId.isEmpty) {
      emit(state.copyWith(
        feedback: _fb(CartFeedbackType.error, 'Your cart is empty'),
      ));
      return false;
    }

    emit(state.copyWith(isUpdating: true, clearFeedback: true));
    final result = await _repository.createCashOrder(
      cartId: cartId,
      details: details,
      phone: phone,
      city: city,
    );
    if (isClosed) return false;

    switch (result) {
      case SuccessRequest():
        emit(CartState(
          feedback: _fb(
            CartFeedbackType.success,
            'Order placed successfully!',
          ),
        ));
        return true;
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isUpdating: false,
          feedback: _fb(
            CartFeedbackType.error,
            ex.message ?? 'Failed to place order',
          ),
        ));
        return false;
    }
  }

  Future<String?> createStripeSession({
    required String details,
    required String phone,
    required String city,
  }) async {
    final cartId = state.cart.cartId;
    if (cartId.isEmpty) return null;

    emit(state.copyWith(isUpdating: true, clearFeedback: true));
    final result = await _repository.createStripeCheckoutSession(
      cartId: cartId,
      details: details,
      phone: phone,
      city: city,
    );
    if (isClosed) return null;

    switch (result) {
      case SuccessRequest(data: final url):
        emit(state.copyWith(isUpdating: false));
        return url;
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isUpdating: false,
          feedback: _fb(
            CartFeedbackType.error,
            ex.message ?? 'Could not open Stripe Checkout',
          ),
        ));
        return null;
    }
  }

  void reset() => emit(const CartState());
}
