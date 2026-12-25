import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:equatable/equatable.dart';

class CatalogState extends Equatable {
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final List<ProductModel> products;
  final int currentPage;
  final int totalPages;
  final CatalogFilter filter;
  final List<String> searchHistory;

  const CatalogState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.products = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.filter = const CatalogFilter(),
    this.searchHistory = const [],
  });

  bool get hasMore => currentPage < totalPages;

  CatalogState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    List<ProductModel>? products,
    int? currentPage,
    int? totalPages,
    CatalogFilter? filter,
    List<String>? searchHistory,
  }) {
    return CatalogState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
      products: products ?? this.products,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      filter: filter ?? this.filter,
      searchHistory: searchHistory ?? this.searchHistory,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isLoadingMore,
        errorMessage,
        products,
        currentPage,
        totalPages,
        filter,
        searchHistory,
      ];
}

class CatalogCubit extends Cubit<CatalogState> {
  final CatalogRepository _repository;
  Timer? _debounce;

  CatalogCubit(this._repository)
      : super(CatalogState(searchHistory: _repository.getSearchHistory()));

  Future<void> loadInitial(CatalogFilter filter) async {
    emit(state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      errorMessage: null,
      products: const [],
      currentPage: 1,
      totalPages: 1,
      filter: filter,
    ));

    if (filter.searchQuery != null && filter.searchQuery!.trim().isNotEmpty) {
      await _repository.saveSearchQuery(filter.searchQuery!.trim());
    }

    final result = await _repository.getProducts(page: 1, filter: filter);
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final page):
        emit(state.copyWith(
          isLoading: false,
          products: page.items,
          currentPage: page.currentPage,
          totalPages: page.totalPages,
          searchHistory: _repository.getSearchHistory(),
        ));
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoading: false,
          errorMessage: ex.message ?? 'Failed to load products',
        ));
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    emit(state.copyWith(isLoadingMore: true));
    final nextPage = state.currentPage + 1;
    final result = await _repository.getProducts(
      page: nextPage,
      filter: state.filter,
    );
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final page):
        final merged = List<ProductModel>.from(state.products)
          ..addAll(page.items);
        emit(state.copyWith(
          isLoadingMore: false,
          products: merged,
          currentPage: page.currentPage,
          totalPages: page.totalPages,
        ));
      case FailureRequest():
        emit(state.copyWith(isLoadingMore: false));
    }
  }

  void searchDebounced(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      loadInitial(state.filter.copyWith(searchQuery: query.trim()));
    });
  }

  Future<void> applyFilter(CatalogFilter newFilter) => loadInitial(newFilter);

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
