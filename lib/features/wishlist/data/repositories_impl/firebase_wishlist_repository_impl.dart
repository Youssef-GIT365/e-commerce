import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseWishlistRepositoryImpl implements WishlistRepository {
  final FirebaseFirestore _firestore;
  final String? Function() _uidProvider;

  FirebaseWishlistRepositoryImpl(
    this._firestore, {
    FirebaseAuth? auth,
    String? Function()? uidProvider,
  }) : _uidProvider =
            uidProvider ?? (() => (auth ?? FirebaseAuth.instance).currentUser?.uid);

  String? get _uid => _uidProvider();

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _firestore.collection('users').doc(uid).collection('wishlist');

  @override
  Future<ApiResult<List<ProductModel>>> getWishlist() async {
    final uid = _uid;
    if (uid == null) return ApiResult.success(data: const []);
    try {
      final snap = await _col(uid).get();
      final list = snap.docs
          .map((d) => ProductModel.fromJson({...d.data(), '_id': d.id}))
          .toList();
      return ApiResult.success(data: list);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<String>> addToWishlist(String productId) async {
    final uid = _uid;
    if (uid == null) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '401', message: 'Please sign in.'),
      );
    }
    try {
      final prodDoc =
          await _firestore.collection('products').doc(productId).get();
      final prodData = prodDoc.data();
      if (prodData != null) {
        await _col(uid).doc(productId).set({...prodData, '_id': productId});
      }
      return ApiResult.success(data: 'Added to wishlist');
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<String>> removeFromWishlist(String productId) async {
    final uid = _uid;
    if (uid == null) return ApiResult.success(data: 'Removed from wishlist');
    try {
      await _col(uid).doc(productId).delete();
      return ApiResult.success(data: 'Removed from wishlist');
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }
}
