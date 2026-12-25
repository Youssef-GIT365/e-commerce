import 'package:bloc_test/bloc_test.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

ProductModel _product(String id, {double price = 1000}) => ProductModel(
      id: id,
      title: 'Product $id',
      description: 'Desc',
      price: price,
      imageCover: '',
      images: const [],
      ratingsAverage: 4.5,
      ratingsQuantity: 10,
      sold: 20,
      quantity: 5,
    );

void main() {
  late MockCatalogRepository repo;

  setUpAll(() {
    registerFallbackValue(const CatalogFilter());
  });

  setUp(() {
    repo = MockCatalogRepository();
    when(() => repo.getSearchHistory()).thenReturn(const []);
    when(() => repo.saveSearchQuery(any())).thenAnswer((_) async {});
  });

  group('CatalogCubit', () {
    blocTest<CatalogCubit, CatalogState>(
      'loads page 1 and appends page 2 on loadMore without losing items',
      build: () {
        when(() => repo.getProducts(
              page: 1,
              limit: any(named: 'limit'),
              filter: any(named: 'filter'),
            )).thenAnswer(
          (_) async => ApiResult.success(
            data: PaginatedProducts(
              items: [_product('1')],
              currentPage: 1,
              totalPages: 2,
            ),
          ),
        );
        when(() => repo.getProducts(
              page: 2,
              limit: any(named: 'limit'),
              filter: any(named: 'filter'),
            )).thenAnswer(
          (_) async => ApiResult.success(
            data: PaginatedProducts(
              items: [_product('2')],
              currentPage: 2,
              totalPages: 2,
            ),
          ),
        );
        return CatalogCubit(repo);
      },
      act: (cubit) async {
        await cubit.loadInitial(const CatalogFilter());
        await cubit.loadMore();
      },
      verify: (cubit) {
        expect(cubit.state.products.map((p) => p.id), ['1', '2']);
        expect(cubit.state.currentPage, 2);
        expect(cubit.state.hasMore, isFalse);
      },
    );

    blocTest<CatalogCubit, CatalogState>(
      'resets to page 1 and clears stale items when filter changes',
      build: () {
        when(() => repo.getProducts(
              page: 1,
              limit: any(named: 'limit'),
              filter: any(named: 'filter'),
            )).thenAnswer(
          (_) async => ApiResult.success(
            data: PaginatedProducts(
              items: [_product('filtered', price: 500)],
              currentPage: 1,
              totalPages: 1,
            ),
          ),
        );
        return CatalogCubit(repo);
      },
      act: (cubit) async {
        await cubit.applyFilter(const CatalogFilter(maxPrice: 500));
      },
      verify: (cubit) {
        expect(cubit.state.currentPage, 1);
        expect(cubit.state.products.single.id, 'filtered');
        expect(cubit.state.filter.maxPrice, 500);
      },
    );
  });
}
