import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/features/auth/domain/entities/sign_up_request.dart';
import 'package:ecommerce_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final SecureSessionManager _session;

  FirebaseAuthRepositoryImpl(this._auth, this._firestore, this._session);

  @override
  Future<ApiResult<bool>> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        return ApiResult.failure(
          exception: ServerFailure(
            statusCode: '401',
            message: 'Sign in failed. Please try again.',
          ),
        );
      }

      String? name = user.displayName;
      String? phone;
      String? address;
      try {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        final data = doc.data();
        if (data != null) {
          name = data['name']?.toString() ?? name;
          phone = data['phone']?.toString();
          address = data['address']?.toString();
        }
      } catch (_) {}

      await _session.saveSession(
        token: user.uid,
        name: name ?? email.split('@').first,
        email: user.email ?? email.trim(),
        phone: phone,
      );
      if (address != null && address.isNotEmpty) {
        await _session.updateUserInfo(address: address);
      }
      return ApiResult.success(data: true);
    } on FirebaseAuthException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: e.code,
          message: _mapAuthError(e),
        ),
      );
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: 'Unexpected error occurred. Please try again.',
        ),
      );
    }
  }

  @override
  Future<ApiResult<bool>> signUp(SignUpRequest data) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: data.email.trim(),
        password: data.password,
      );
      final user = cred.user;
      if (user == null) {
        return ApiResult.failure(
          exception: ServerFailure(
            statusCode: '500',
            message: 'Could not create account.',
          ),
        );
      }

      await user.updateDisplayName(data.name.trim());
      await _firestore.collection('users').doc(user.uid).set({
        'name': data.name.trim(),
        'email': data.email.trim(),
        'phone': data.phone.trim(),
        'address': 'Cairo, Egypt',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _session.saveSession(
        token: user.uid,
        name: data.name.trim(),
        email: data.email.trim(),
        phone: data.phone.trim(),
      );
      return ApiResult.success(data: true);
    } on FirebaseAuthException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: e.code,
          message: _mapAuthError(e),
        ),
      );
    } catch (_) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: 'Registration failed. Please try again.',
        ),
      );
    }
  }

  @override
  Future<ApiResult<String>> forgotPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return ApiResult.success(
        data: 'Password reset link sent to ${email.trim()}. Check your inbox.',
      );
    } on FirebaseAuthException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: e.code,
          message: _mapAuthError(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<bool>> verifyResetCode(String resetCode) async {
    // Firebase Auth handles password reset via secure email link.
    return ApiResult.success(data: true);
  }

  @override
  Future<ApiResult<bool>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return ApiResult.success(data: true);
    } on FirebaseAuthException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: e.code,
          message: _mapAuthError(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<bool>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String rePassword,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null || user.email == null) {
        return ApiResult.failure(
          exception: ServerFailure(
            statusCode: '401',
            message: 'Please sign in first.',
          ),
        );
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      return ApiResult.success(data: true);
    } on FirebaseAuthException catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: e.code,
          message: _mapAuthError(e),
        ),
      );
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
