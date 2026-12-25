import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/features/profile/data/repositories_impl/profile_repository_impl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseProfileRepositoryImpl implements ProfileRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final SecureSessionManager _session;

  FirebaseProfileRepositoryImpl(this._auth, this._firestore, this._session);

  @override
  Future<ApiResult<bool>> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '401', message: 'Please sign in.'),
      );
    }
    try {
      await _firestore.collection('users').doc(user.uid).set(
        {
          'name': name,
          'email': email,
          'phone': phone,
          'address': address,
        },
        SetOptions(merge: true),
      );
      await user.updateDisplayName(name);
      await _session.updateUserInfo(
        name: name,
        email: email,
        phone: phone,
        address: address,
      );
      return ApiResult.success(data: true);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }
}
