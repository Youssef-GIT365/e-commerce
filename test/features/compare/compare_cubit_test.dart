import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/compare/presentation/cubit/compare_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

ProductModel _p(String id, double price, double rating) => ProductModel(
      id: id,
      title: 'P $id',
      description: '',
      price: price,
      imageCover: '',
      images: const [],
      ratingsAverage: rating,
      ratingsQuantity: 5,
      sold: 1,
      quantity: 3,
    );

void main() {
  group('CompareCubit', () {
    test('enforces max 3 products and identifies best price and top rating', () {
      final cubit = CompareCubit();
      expect(cubit.toggle(_p('1', 2000, 4.9)), isTrue);
      expect(cubit.toggle(_p('2', 1200, 4.3)), isTrue);
      expect(cubit.toggle(_p('3', 1800, 4.6)), isTrue);
      expect(cubit.toggle(_p('4', 900, 4.0)), isFalse);

      expect(cubit.state.products.length, 3);
      expect(cubit.state.bestPriceProductId, '2');
      expect(cubit.state.topRatedProductId, '1');

      cubit.close();
    });
  });
}
