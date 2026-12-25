import 'package:ecommerce_app/core/cache/cache_manager.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/addresses/data/repositories_impl/firebase_addresses_repository_impl.dart';
import 'package:ecommerce_app/features/cart/data/repositories_impl/firebase_cart_repository_impl.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/data/repositories_impl/firebase_catalog_repository_impl.dart';
import 'package:ecommerce_app/features/orders/data/repositories_impl/firebase_orders_repository_impl.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late CacheManager cache;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    firestore = FakeFirebaseFirestore();
    cache = CacheManager(prefs);
  });

  group('Firebase Repositories (FakeFirebaseFirestore)', () {
    test('Catalog auto-seeds products and supports category/price/sort filters',
        () async {
      final repo = FirebaseCatalogRepositoryImpl(firestore, cache);

      final all = await repo.getProducts();
      expect(all, isA<SuccessRequest<PaginatedProducts>>());
      final items = (all as SuccessRequest<PaginatedProducts>).data.items;
      expect(items.length, greaterThanOrEqualTo(8));

      final fashion = await repo.getProducts(
        filter: const CatalogFilter(
          categoryId: 'cat_fashion',
          maxPrice: 5000,
          sort: 'price',
        ),
      );
      final fashionItems =
          (fashion as SuccessRequest<PaginatedProducts>).data.items;
      expect(fashionItems, isNotEmpty);
      expect(
        fashionItems.every((p) => p.effectivePrice <= 5000),
        isTrue,
      );
    });

    test('Cart adds product, places cash order atomically, and appears in Orders',
        () async {
      final catalog = FirebaseCatalogRepositoryImpl(firestore, cache);
      await catalog.getProducts(); // triggers seeding

      final cartRepo = FirebaseCartRepositoryImpl(
        firestore,
        uidProvider: () => 'uid_test_1',
      );
      final ordersRepo = FirebaseOrdersRepositoryImpl(firestore);

      final addRes = await cartRepo.addToCart('prod_sony_xm5');
      expect(addRes, isA<SuccessRequest<String>>());

      final cartRes = await cartRepo.getCart();
      final cart = (cartRes as SuccessRequest).data;
      expect(cart.products.length, 1);
      expect(cart.totalCartPrice, 12490);

      final orderRes = await cartRepo.createCashOrder(
        cartId: 'uid_test_1',
        details: 'Villa 14, New Cairo',
        phone: '01012345678',
        city: 'Cairo',
      );
      expect(orderRes, isA<SuccessRequest<bool>>());

      // Cart is cleared atomically
      final afterCart = (await cartRepo.getCart() as SuccessRequest).data;
      expect(afterCart.products, isEmpty);

      // Order is visible in OrdersRepository
      final orders = (await ordersRepo.getUserOrders('uid_test_1')
              as SuccessRequest)
          .data;
      expect(orders.length, 1);
      expect(orders.first.totalOrderPrice, 12490);
    });

    test('Addresses CRUD persists under users/{uid}/addresses', () async {
      final repo = FirebaseAddressesRepositoryImpl(
        firestore,
        uidProvider: () => 'uid_addr_1',
      );

      final added = await repo.addAddress(
        name: 'Home',
        details: 'Road 9, Maadi',
        phone: '01012345678',
        city: 'Cairo',
      );
      final list = (added as SuccessRequest).data;
      expect(list.length, 1);
      expect(list.first.name, 'Home');

      final afterDelete = await repo.deleteAddress(list.first.id);
      expect((afterDelete as SuccessRequest).data, isEmpty);
    });
  });
}
