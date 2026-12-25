import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_interface.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/network/end_points.dart';
import 'package:ecommerce_app/features/addresses/data/models/address_model.dart';
import 'package:equatable/equatable.dart';

abstract class AddressesRepository {
  Future<ApiResult<List<AddressModel>>> getAddresses();
  Future<ApiResult<List<AddressModel>>> addAddress({
    required String name,
    required String details,
    required String phone,
    required String city,
  });
  Future<ApiResult<List<AddressModel>>> deleteAddress(String id);
}

class AddressesRepositoryImpl implements AddressesRepository {
  final ApiInterface _api;

  AddressesRepositoryImpl(this._api);

  List<AddressModel> _parseList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(AddressModel.fromJson)
        .toList();
  }

  @override
  Future<ApiResult<List<AddressModel>>> getAddresses() async {
    try {
      final Response response = await _api.get(EndPoints.addresses);
      return ApiResult.success(data: _parseList(response.data['data']));
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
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
    try {
      final Response response = await _api.post(
        EndPoints.addresses,
        body: {
          'name': name,
          'details': details,
          'phone': phone,
          'city': city,
        },
      );
      return ApiResult.success(data: _parseList(response.data['data']));
    } catch (e) {
      return ApiResult.failure(
        exception: ServerFailure(
          statusCode: '0',
          message: DioApiClient.extractErrorMessage(e),
        ),
      );
    }
  }

  @override
  Future<ApiResult<List<AddressModel>>> deleteAddress(String id) async {
    try {
      final Response response = await _api.delete(EndPoints.addressById(id));
      return ApiResult.success(data: _parseList(response.data['data']));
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

class AddressesState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final List<AddressModel> addresses;

  const AddressesState({
    this.isLoading = false,
    this.errorMessage,
    this.addresses = const [],
  });

  AddressesState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<AddressModel>? addresses,
  }) {
    return AddressesState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      addresses: addresses ?? this.addresses,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, addresses];
}

class AddressesCubit extends Cubit<AddressesState> {
  final AddressesRepository _repository;

  AddressesCubit(this._repository) : super(const AddressesState());

  Future<void> loadAddresses() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.getAddresses();
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final list):
        emit(state.copyWith(isLoading: false, addresses: list));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Failed to load addresses',
        ));
    }
  }

  Future<bool> addAddress({
    required String name,
    required String details,
    required String phone,
    required String city,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.addAddress(
      name: name,
      details: details,
      phone: phone,
      city: city,
    );
    if (isClosed) return false;

    switch (result) {
      case SuccessRequest(data: final list):
        emit(state.copyWith(isLoading: false, addresses: list));
        return true;
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Failed to save address',
        ));
        return false;
    }
  }

  Future<void> deleteAddress(String id) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _repository.deleteAddress(id);
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final list):
        emit(state.copyWith(isLoading: false, addresses: list));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Failed to delete address',
        ));
    }
  }
}
