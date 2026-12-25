import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:ecommerce_app/features/concierge/presentation/cubit/concierge_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late MockCatalogRepository repo;

  setUpAll(() {
    registerFallbackValue(const CatalogFilter());
  });

  setUp(() {
    repo = MockCatalogRepository();
  });

  test('ConciergeCubit extracts budget from prompt and returns recommendations',
      () async {
    when(() => repo.getProducts(
          page: 1,
          limit: any(named: 'limit'),
          filter: any(named: 'filter'),
        )).thenAnswer(
      (_) async => ApiResult.success(
        data: const PaginatedProducts(
          items: [
            ProductModel(
              id: 'p1',
              title: 'Sony Headphones',
              description: 'Audio',
              price: 3500,
              imageCover: '',
              images: [],
              ratingsAverage: 4.8,
              ratingsQuantity: 20,
              sold: 50,
              quantity: 5,
            ),
          ],
          currentPage: 1,
          totalPages: 1,
        ),
      ),
    );

    final cubit = ConciergeCubit(repo);
    await cubit.ask('Gift under 5,000 EGP');

    expect(cubit.state.messages.length, 2);
    expect(cubit.state.messages.last.recommendations.length, 1);
    expect(cubit.state.messages.last.text, contains('5000'));
    verify(
      () => repo.getProducts(
        page: 1,
        limit: 30,
        filter: const CatalogFilter(maxPrice: 5000, sort: '-sold'),
      ),
    ).called(1);

    await cubit.close();
  });
}
