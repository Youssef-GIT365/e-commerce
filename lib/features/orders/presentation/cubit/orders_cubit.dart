import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/network/end_points.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/features/cart/data/models/cart_models.dart';
import 'package:equatable/equatable.dart';

class OrderModel extends Equatable {
  final String id;
  final double totalOrderPrice;
  final String paymentMethodType;
  final bool isPaid;
  final bool isDelivered;
  final DateTime? createdAt;
  final List<CartItemModel> cartItems;

  const OrderModel({
    required this.id,
    required this.totalOrderPrice,
    required this.paymentMethodType,
    required this.isPaid,
    required this.isDelivered,
    this.createdAt,
    this.cartItems = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['cartItems'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map<String, dynamic>>()
            .map(CartItemModel.fromJson)
            .toList()
        : <CartItemModel>[];

    return OrderModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      totalOrderPrice: (json['totalOrderPrice'] as num?)?.toDouble() ?? 0.0,
      paymentMethodType: (json['paymentMethodType'] ?? 'cash').toString(),
      isPaid: json['isPaid'] == true,
      isDelivered: json['isDelivered'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      cartItems: items,
    );
  }

  @override
  List<Object?> get props => [
        id,
        totalOrderPrice,
        paymentMethodType,
        isPaid,
        isDelivered,
        createdAt,
        cartItems,
      ];
}

abstract class OrdersRepository {
  Future<ApiResult<List<OrderModel>>> getUserOrders(String userId);
}

class OrdersRepositoryImpl implements OrdersRepository {
  final ApiInterface _api;

  OrdersRepositoryImpl(this._api);

  @override
  Future<ApiResult<List<OrderModel>>> getUserOrders(String userId) async {
    try {
      final Response response = await _api.get(EndPoints.userOrders(userId));
      final raw = response.data;
      final list = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(OrderModel.fromJson)
              .toList()
              .reversed
              .toList()
          : <OrderModel>[];
      return ApiResult.success(data: list);
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }
}

class OrdersState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final List<OrderModel> orders;

  const OrdersState({
    this.isLoading = false,
    this.errorMessage,
    this.orders = const [],
  });

  OrdersState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<OrderModel>? orders,
  }) {
    return OrdersState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      orders: orders ?? this.orders,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, orders];
}

class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepository _repository;
  final SecureSessionManager _session;
  final String? Function()? _uidProvider;

  OrdersCubit(
    this._repository,
    this._session, {
    String? Function()? uidProvider,
  })  : _uidProvider = uidProvider,
        super(const OrdersState());

  Future<void> loadOrders() async {
    final userId = _uidProvider?.call() ?? _session.userId ?? _session.token;
    if (userId == null || userId.isEmpty) {
      emit(const OrdersState());
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.getUserOrders(userId);
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final list):
        emit(state.copyWith(isLoading: false, orders: list));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Failed to load orders',
        ));
    }
  }

  void reset() => emit(const OrdersState());
}
