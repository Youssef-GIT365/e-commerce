import 'package:bloc_test/bloc_test.dart';
import 'package:ecommerce_app/core/failures/server_failure.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/cart/data/models/cart_models.dart';
import 'package:ecommerce_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCartRepository extends Mock implements CartRepository {}

ProductModel _prod(String id, double price) => ProductModel(
      id: id,
      title: 'Item $id',
      description: '',
      price: price,
      imageCover: '',
      images: const [],
      ratingsAverage: 4.5,
      ratingsQuantity: 10,
      sold: 5,
      quantity: 10,
    );

void main() {
  late MockCartRepository repo;

  setUp(() {
    repo = MockCartRepository();
  });

  group('CartCubit', () {
    blocTest<CartCubit, CartState>(
      'loads cart and computes free shipping progress',
      build: () {
        when(() => repo.getCart()).thenAnswer(
          (_) async => ApiResult.success(
            data: CartModel(
              cartId: 'c1',
              numOfCartItems: 1,
              totalCartPrice: 750,
              products: [
                CartItemModel(
                  id: 'ci1',
                  count: 1,
                  price: 750,
                  product: _prod('p1', 750),
                ),
              ],
            ),
          ),
        );
        return CartCubit(repo);
      },
      act: (cubit) => cubit.loadCart(),
      verify: (cubit) {
        expect(cubit.state.cart.numOfCartItems, 1);
        expect(cubit.state.freeShippingProgress, 0.5);
        expect(cubit.state.hasFreeShipping, isFalse);
      },
    );

    blocTest<CartCubit, CartState>(
      'removeItem emits removedWithUndo feedback with productId and count',
      build: () {
        when(() => repo.removeCartItem('p1')).thenAnswer(
          (_) async => ApiResult.success(data: const CartModel()),
        );
        return CartCubit(repo);
      },
      seed: () => CartState(
        cart: CartModel(
          cartId: 'c1',
          numOfCartItems: 1,
          totalCartPrice: 500,
          products: [
            CartItemModel(
              id: 'ci1',
              count: 2,
              price: 250,
              product: _prod('p1', 250),
            ),
          ],
        ),
      ),
      act: (cubit) => cubit.removeItem('p1'),
      verify: (cubit) {
        expect(cubit.state.cart.products, isEmpty);
        expect(cubit.state.feedback?.type, CartFeedbackType.removedWithUndo);
        expect(cubit.state.feedback?.undoProductId, 'p1');
        expect(cubit.state.feedback?.undoCount, 2);
      },
    );

    blocTest<CartCubit, CartState>(
      'emits error feedback when addToCart fails',
      build: () {
        when(() => repo.addToCart('p1')).thenAnswer(
          (_) async => ApiResult.failure(
            exception: ServerFailure(statusCode: '500', message: 'Server down'),
          ),
        );
        return CartCubit(repo);
      },
      act: (cubit) => cubit.addToCart('p1'),
      verify: (cubit) {
        expect(cubit.state.feedback?.type, CartFeedbackType.error);
        expect(cubit.state.feedback?.message, 'Server down');
      },
    );
  });
}
