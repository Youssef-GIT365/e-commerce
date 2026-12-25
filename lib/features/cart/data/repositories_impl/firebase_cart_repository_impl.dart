import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/cart/data/models/cart_models.dart';
import 'package:ecommerce_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseCartRepositoryImpl implements CartRepository {
  final FirebaseFirestore _firestore;
  final String? Function() _uidProvider;

  FirebaseCartRepositoryImpl(
    this._firestore, {
    FirebaseAuth? auth,
    String? Function()? uidProvider,
  }) : _uidProvider =
            uidProvider ?? (() => (auth ?? FirebaseAuth.instance).currentUser?.uid);

  String? get _uid => _uidProvider();

  CollectionReference<Map<String, dynamic>> _cartCol(String uid) =>
      _firestore.collection('users').doc(uid).collection('cart');

  Future<CartModel> _fetchCart(String uid) async {
    final snap = await _cartCol(uid).get();
    final items = <CartItemModel>[];
    double total = 0;

    for (final doc in snap.docs) {
      final data = doc.data();
      final count = (data['count'] as num?)?.toInt() ?? 1;
      final price = (data['price'] as num?)?.toDouble() ?? 0.0;
      final prodMap = data['product'];
      final product = prodMap is Map
          ? ProductModel.fromJson(Map<String, dynamic>.from(prodMap))
          : ProductModel(
              id: doc.id,
              title: 'Product',
              description: '',
              price: price,
              imageCover: '',
              images: const [],
              ratingsAverage: 0,
              ratingsQuantity: 0,
              sold: 0,
              quantity: 1,
            );
      total += price * count;
      items.add(CartItemModel(
        id: doc.id,
        count: count,
        price: price,
        product: product,
      ));
    }

    return CartModel(
      cartId: uid,
      numOfCartItems: items.fold<int>(0, (totalCount, i) => totalCount + i.count),
      totalCartPrice: total,
      products: items,
    );
  }

  @override
  Future<ApiResult<CartModel>> getCart() async {
    final uid = _uid;
    if (uid == null) return ApiResult.success(data: const CartModel());
    try {
      return ApiResult.success(data: await _fetchCart(uid));
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<String>> addToCart(String productId) async {
    final uid = _uid;
    if (uid == null) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '401', message: 'Please sign in.'),
      );
    }
    try {
      final itemRef = _cartCol(uid).doc(productId);
      final existing = await itemRef.get();

      if (existing.exists) {
        final currentCount = (existing.data()?['count'] as num?)?.toInt() ?? 1;
        await itemRef.update({'count': currentCount + 1});
      } else {
        final prodDoc =
            await _firestore.collection('products').doc(productId).get();
        final prodData = prodDoc.data();
        if (prodData == null) {
          return ApiResult.failure(
            exception: ServerFailure(
              statusCode: '404',
              message: 'Product not found',
            ),
          );
        }
        final product = ProductModel.fromJson({...prodData, '_id': prodDoc.id});
        await itemRef.set({
          'count': 1,
          'price': product.effectivePrice,
          'product': product.toJson(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return ApiResult.success(data: 'Added to cart');
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<CartModel>> updateCartQuantity(
    String productId,
    int count,
  ) async {
    final uid = _uid;
    if (uid == null) return ApiResult.success(data: const CartModel());
    try {
      await _cartCol(uid).doc(productId).update({'count': count});
      return ApiResult.success(data: await _fetchCart(uid));
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<CartModel>> removeCartItem(String productId) async {
    final uid = _uid;
    if (uid == null) return ApiResult.success(data: const CartModel());
    try {
      await _cartCol(uid).doc(productId).delete();
      return ApiResult.success(data: await _fetchCart(uid));
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<bool>> clearCart() async {
    final uid = _uid;
    if (uid == null) return ApiResult.success(data: true);
    try {
      final snap = await _cartCol(uid).get();
      final batch = _firestore.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      return ApiResult.success(data: true);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<bool>> createCashOrder({
    required String cartId,
    required String details,
    required String phone,
    required String city,
  }) async {
    final uid = _uid;
    if (uid == null) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '401', message: 'Please sign in.'),
      );
    }
    try {
      final cart = await _fetchCart(uid);
      if (cart.products.isEmpty) {
        return ApiResult.failure(
          exception:
              ServerFailure(statusCode: '400', message: 'Your cart is empty.'),
        );
      }

      final batch = _firestore.batch();
      final orderRef = _firestore.collection('orders').doc();
      batch.set(orderRef, {
        'userId': uid,
        'totalOrderPrice': cart.totalCartPrice,
        'paymentMethodType': 'cash',
        'isPaid': false,
        'isDelivered': false,
        'shippingAddress': {
          'details': details,
          'phone': phone,
          'city': city,
        },
        'cartItems': cart.products
            .map((i) => {
                  '_id': i.id,
                  'count': i.count,
                  'price': i.price,
                  'product': i.product.toJson(),
                })
            .toList(),
        'createdAt': DateTime.now().toIso8601String(),
      });

      final cartSnap = await _cartCol(uid).get();
      for (final doc in cartSnap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      return ApiResult.success(data: true);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<String>> createStripeCheckoutSession({
    required String cartId,
    required String details,
    required String phone,
    required String city,
  }) async {
    // In client-only Firebase mode without Cloud Functions Stripe secret,
    // record a paid sandbox order directly or prompt COD.
    final uid = _uid;
    if (uid == null) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '401', message: 'Please sign in.'),
      );
    }
    try {
      final cart = await _fetchCart(uid);
      final batch = _firestore.batch();
      final orderRef = _firestore.collection('orders').doc();
      batch.set(orderRef, {
        'userId': uid,
        'totalOrderPrice': cart.totalCartPrice,
        'paymentMethodType': 'card',
        'isPaid': true,
        'isDelivered': false,
        'shippingAddress': {
          'details': details,
          'phone': phone,
          'city': city,
        },
        'cartItems': cart.products
            .map((i) => {
                  '_id': i.id,
                  'count': i.count,
                  'price': i.price,
                  'product': i.product.toJson(),
                })
            .toList(),
        'createdAt': DateTime.now().toIso8601String(),
      });
      final cartSnap = await _cartCol(uid).get();
      for (final doc in cartSnap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      return ApiResult.success(data: 'https://velora.app/payment-success');
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }
}
