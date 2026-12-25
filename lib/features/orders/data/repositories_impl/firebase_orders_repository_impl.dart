import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/orders/presentation/cubit/orders_cubit.dart';

class FirebaseOrdersRepositoryImpl implements OrdersRepository {
  final FirebaseFirestore _firestore;

  FirebaseOrdersRepositoryImpl(this._firestore);

  @override
  Future<ApiResult<List<OrderModel>>> getUserOrders(String userId) async {
    try {
      final snap = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .get();

      final list = snap.docs
          .map((d) => OrderModel.fromJson({...d.data(), 'id': d.id}))
          .toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));

      return ApiResult.success(data: list);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(statusCode: '0', message: e.toString()),
      );
    }
  }
}
