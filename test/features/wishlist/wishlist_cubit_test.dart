import 'package:bloc_test/bloc_test.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:ecommerce_app/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWishlistRepository extends Mock implements WishlistRepository {}

const _sampleProduct = ProductModel(
  id: 'p1',
  title: 'Headphones',
  description: 'ANC',
  price: 1200,
  imageCover: '',
  images: [],
  ratingsAverage: 4.8,
  ratingsQuantity: 20,
  sold: 10,
  quantity: 5,
);

void main() {
  late MockWishlistRepository repo;

  setUp(() {
    repo = MockWishlistRepository();
  });

  group('WishlistCubit', () {
    blocTest<WishlistCubit, WishlistState>(
      'optimistically adds product and rolls back on failure',
      build: () {
        when(() => repo.addToWishlist('p1')).thenAnswer(
          (_) async => ApiResult.failure(
            exception: ServerFailure(statusCode: '500', message: 'Network error'),
          ),
        );
        return WishlistCubit(repo);
      },
      act: (cubit) => cubit.toggleWishlist(_sampleProduct),
      verify: (cubit) {
        expect(cubit.state.isFavourite('p1'), isFalse);
        expect(cubit.state.items, isEmpty);
        expect(cubit.state.errorMessage, 'Network error');
      },
    );
  });
}
