import 'package:ecommerce_app/core/cubits/cart_cubit.dart';
import 'package:ecommerce_app/core/cubits/categories_cubit.dart';
import 'package:ecommerce_app/core/cubits/home_cubit.dart';
import 'package:ecommerce_app/core/cubits/products_cubit.dart';
import 'package:ecommerce_app/core/cubits/wishlist_cubit.dart';
import 'package:ecommerce_app/core/network/dio_api_client.dart';
import 'package:ecommerce_app/core/repository/store_repository.dart';
import 'package:ecommerce_app/core/service/session_manager.dart';
import 'package:ecommerce_app/features/auth/di/auth_di.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

var getIt = GetIt.instance;

class AppDi {
  static Future<void> setup() async {
    final prefs = await SharedPreferences.getInstance();

    if (!getIt.isRegistered<SessionManager>()) {
      getIt.registerLazySingleton<SessionManager>(() => SessionManager(prefs));
    }

    if (!getIt.isRegistered<DioApiClient>()) {
      getIt.registerLazySingleton<DioApiClient>(
        () => DioApiClient(getIt<SessionManager>()),
      );
    }

    if (!getIt.isRegistered<StoreRepository>()) {
      getIt.registerLazySingleton<StoreRepository>(
        () => StoreRepository(getIt<DioApiClient>()),
      );
    }

    if (!getIt.isRegistered<HomeCubit>()) {
      getIt.registerFactory<HomeCubit>(
        () => HomeCubit(getIt<StoreRepository>()),
      );
    }

    if (!getIt.isRegistered<CategoriesCubit>()) {
      getIt.registerFactory<CategoriesCubit>(
        () => CategoriesCubit(getIt<StoreRepository>()),
      );
    }

    if (!getIt.isRegistered<ProductsCubit>()) {
      getIt.registerFactory<ProductsCubit>(
        () => ProductsCubit(getIt<StoreRepository>()),
      );
    }

    if (!getIt.isRegistered<WishlistCubit>()) {
      getIt.registerLazySingleton<WishlistCubit>(
        () => WishlistCubit(getIt<StoreRepository>()),
      );
    }

    if (!getIt.isRegistered<CartCubit>()) {
      getIt.registerLazySingleton<CartCubit>(
        () => CartCubit(getIt<StoreRepository>()),
      );
    }

    AuthDi.setup();
  }
}
