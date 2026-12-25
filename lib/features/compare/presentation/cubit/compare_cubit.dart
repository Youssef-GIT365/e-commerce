import 'package:bloc/bloc.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:equatable/equatable.dart';

class CompareState extends Equatable {
  static const int maxItems = 3;
  final List<ProductModel> products;

  const CompareState({this.products = const []});

  bool contains(String productId) => products.any((p) => p.id == productId);

  String? get bestPriceProductId {
    if (products.length < 2) return null;
    ProductModel best = products.first;
    for (final p in products.skip(1)) {
      if (p.effectivePrice < best.effectivePrice) best = p;
    }
    return best.id;
  }

  String? get topRatedProductId {
    if (products.length < 2) return null;
    ProductModel best = products.first;
    for (final p in products.skip(1)) {
      if (p.ratingsAverage > best.ratingsAverage) best = p;
    }
    return best.id;
  }

  @override
  List<Object?> get props => [products];
}

class CompareCubit extends Cubit<CompareState> {
  CompareCubit() : super(const CompareState());

  bool toggle(ProductModel product) {
    final current = List<ProductModel>.from(state.products);
    final idx = current.indexWhere((p) => p.id == product.id);
    if (idx != -1) {
      current.removeAt(idx);
      emit(CompareState(products: current));
      return true;
    }
    if (current.length >= CompareState.maxItems) {
      return false;
    }
    current.add(product);
    emit(CompareState(products: current));
    return true;
  }

  void remove(String productId) {
    final updated = state.products.where((p) => p.id != productId).toList();
    emit(CompareState(products: updated));
  }

  void clear() => emit(const CompareState());
}
