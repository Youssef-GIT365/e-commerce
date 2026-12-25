import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:equatable/equatable.dart';

class CategoriesState extends Equatable {
  final bool isLoadingCategories;
  final bool isLoadingSubCategories;
  final String? errorMessage;
  final List<CategoryModel> categories;
  final List<SubCategoryModel> subCategories;
  final int selectedIndex;

  const CategoriesState({
    this.isLoadingCategories = false,
    this.isLoadingSubCategories = false,
    this.errorMessage,
    this.categories = const [],
    this.subCategories = const [],
    this.selectedIndex = 0,
  });

  CategoryModel? get selectedCategory =>
      categories.isNotEmpty && selectedIndex < categories.length
          ? categories[selectedIndex]
          : null;

  CategoriesState copyWith({
    bool? isLoadingCategories,
    bool? isLoadingSubCategories,
    String? errorMessage,
    List<CategoryModel>? categories,
    List<SubCategoryModel>? subCategories,
    int? selectedIndex,
  }) {
    return CategoriesState(
      isLoadingCategories: isLoadingCategories ?? this.isLoadingCategories,
      isLoadingSubCategories:
          isLoadingSubCategories ?? this.isLoadingSubCategories,
      errorMessage: errorMessage,
      categories: categories ?? this.categories,
      subCategories: subCategories ?? this.subCategories,
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }

  @override
  List<Object?> get props => [
        isLoadingCategories,
        isLoadingSubCategories,
        errorMessage,
        categories,
        subCategories,
        selectedIndex,
      ];
}

class CategoriesCubit extends Cubit<CategoriesState> {
  final CatalogRepository _repository;

  CategoriesCubit(this._repository) : super(const CategoriesState());

  Future<void> loadCategories() async {
    emit(state.copyWith(isLoadingCategories: true, errorMessage: null));
    final result = await _repository.getCategories();
    if (isClosed) return;

    switch (result) {
      case SuccessRequest(data: final categories):
        emit(state.copyWith(
          isLoadingCategories: false,
          categories: categories,
          selectedIndex: 0,
        ));
        if (categories.isNotEmpty) {
          await _loadSubCategories(categories.first.id);
        }
      case FailureRequest(exception: final ex):
        emit(state.copyWith(
          isLoadingCategories: false,
          errorMessage: ex.message ?? 'Failed to load categories',
        ));
    }
  }

  Future<void> selectCategory(int index) async {
    if (index < 0 || index >= state.categories.length) return;
    emit(state.copyWith(selectedIndex: index));
    await _loadSubCategories(state.categories[index].id);
  }

  Future<void> _loadSubCategories(String categoryId) async {
    emit(state.copyWith(isLoadingSubCategories: true));
    final result = await _repository.getSubCategories(categoryId);
    if (isClosed) return;
    switch (result) {
      case SuccessRequest(data: final subs):
        emit(state.copyWith(
          isLoadingSubCategories: false,
          subCategories: subs,
        ));
      case FailureRequest():
        emit(state.copyWith(
          isLoadingSubCategories: false,
          subCategories: const [],
        ));
    }
  }
}
