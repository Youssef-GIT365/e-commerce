import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/addresses/data/models/address_model.dart';
import 'package:ecommerce_app/features/addresses/presentation/cubit/addresses_cubit.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAddressesRepositoryImpl implements AddressesRepository {
  final FirebaseFirestore _firestore;
  final String? Function() _uidProvider;

  FirebaseAddressesRepositoryImpl(
    this._firestore, {
    FirebaseAuth? auth,
    String? Function()? uidProvider,
  }) : _uidProvider =
            uidProvider ?? (() => (auth ?? FirebaseAuth.instance).currentUser?.uid);

  String? get _uid => _uidProvider();

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _firestore.collection('users').doc(uid).collection('addresses');

  Future<List<AddressModel>> _fetch(String uid) async {
    final snap = await _col(uid).get();
    return snap.docs
        .map((d) => AddressModel.fromJson({...d.data(), '_id': d.id}))
        .toList();
  }

  @override
  Future<ApiResult<List<AddressModel>>> getAddresses() async {
    final uid = _uid;
    if (uid == null) return ApiResult.success(data: const []);
    try {
      return ApiResult.success(data: await _fetch(uid));
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<List<AddressModel>>> addAddress({
    required String name,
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
      await _col(uid).add({
        'name': name,
        'details': details,
        'phone': phone,
        'city': city,
      });
      return ApiResult.success(data: await _fetch(uid));
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }

  @override
  Future<ApiResult<List<AddressModel>>> deleteAddress(String id) async {
    final uid = _uid;
    if (uid == null) return ApiResult.success(data: const []);
    try {
      await _col(uid).doc(id).delete();
      return ApiResult.success(data: await _fetch(uid));
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }
}
