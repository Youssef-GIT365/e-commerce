import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/core/cache/cache_manager.dart';
import 'package:ecommerce_app/core/connectivity/connectivity_cubit.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/settings/settings_cubit.dart';
import 'package:ecommerce_app/features/addresses/data/repositories_impl/firebase_addresses_repository_impl.dart';
import 'package:ecommerce_app/features/addresses/presentation/cubit/addresses_cubit.dart';
import 'package:ecommerce_app/features/auth/di/auth_di.dart';
import 'package:ecommerce_app/features/cart/data/repositories_impl/firebase_cart_repository_impl.dart';
import 'package:ecommerce_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/catalog/data/repositories_impl/firebase_catalog_repository_impl.dart';
import 'package:ecommerce_app/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/categories_cubit.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/product_details_cubit.dart';
import 'package:ecommerce_app/features/compare/presentation/cubit/compare_cubit.dart';
import 'package:ecommerce_app/features/concierge/presentation/cubit/concierge_cubit.dart';
import 'package:ecommerce_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:ecommerce_app/features/orders/data/repositories_impl/firebase_orders_repository_impl.dart';
import 'package:ecommerce_app/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:ecommerce_app/features/profile/data/repositories_impl/firebase_profile_repository_impl.dart';
import 'package:ecommerce_app/features/profile/data/repositories_impl/profile_repository_impl.dart';
import 'package:ecommerce_app/features/wishlist/data/repositories_impl/firebase_wishlist_repository_impl.dart';
import 'package:ecommerce_app/features/wishlist/domain/repositories/wishlist_repository.dart';
import 'package:ecommerce_app/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

class AppDi {
  static Future<void> setup({
    SharedPreferences? sharedPreferences,
    SecureKeyValueStore? secureStore,
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) async {
    final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
    final store = secureStore ?? const FlutterSecureKeyValueStore();

    if (!getIt.isRegistered<FirebaseAuth>()) {
      getIt.registerLazySingleton<FirebaseAuth>(
        () => firebaseAuth ?? FirebaseAuth.instance,
      );
    }

    if (!getIt.isRegistered<FirebaseFirestore>()) {
      getIt.registerLazySingleton<FirebaseFirestore>(
        () => firestore ?? FirebaseFirestore.instance,
      );
    }

    if (!getIt.isRegistered<SecureSessionManager>()) {
      final session = SecureSessionManager(store, prefs);
      await session.init();
      // Keep local session in sync with FirebaseAuth user on launch
      final fbUser = getIt<FirebaseAuth>().currentUser;
      if (fbUser != null && !session.isLoggedIn) {
        await session.saveSession(
          token: fbUser.uid,
          name: fbUser.displayName,
          email: fbUser.email,
        );
      } else if (fbUser == null && session.isLoggedIn) {
        await session.clearSession();
      }
      getIt.registerSingleton<SecureSessionManager>(session);
    }

    if (!getIt.isRegistered<CacheManager>()) {
      getIt.registerLazySingleton<CacheManager>(() => CacheManager(prefs));
    }

    if (!getIt.isRegistered<SettingsCubit>()) {
      getIt.registerLazySingleton<SettingsCubit>(() => SettingsCubit(prefs));
    }

    if (!getIt.isRegistered<ConnectivityCubit>()) {
      getIt.registerLazySingleton<ConnectivityCubit>(() => ConnectivityCubit());
    }

    if (!getIt.isRegistered<CatalogRepository>()) {
      getIt.registerLazySingleton<CatalogRepository>(
        () => FirebaseCatalogRepositoryImpl(
          getIt<FirebaseFirestore>(),
          getIt<CacheManager>(),
        ),
      );
    }

    if (!getIt.isRegistered<CartRepository>()) {
      getIt.registerLazySingleton<CartRepository>(
        () => FirebaseCartRepositoryImpl(
          getIt<FirebaseFirestore>(),
          auth: getIt<FirebaseAuth>(),
        ),
      );
    }

    if (!getIt.isRegistered<WishlistRepository>()) {
      getIt.registerLazySingleton<WishlistRepository>(
        () => FirebaseWishlistRepositoryImpl(
          getIt<FirebaseFirestore>(),
          auth: getIt<FirebaseAuth>(),
        ),
      );
    }

    if (!getIt.isRegistered<AddressesRepository>()) {
      getIt.registerLazySingleton<AddressesRepository>(
        () => FirebaseAddressesRepositoryImpl(
          getIt<FirebaseFirestore>(),
          auth: getIt<FirebaseAuth>(),
        ),
      );
    }

    if (!getIt.isRegistered<OrdersRepository>()) {
      getIt.registerLazySingleton<OrdersRepository>(
        () => FirebaseOrdersRepositoryImpl(getIt<FirebaseFirestore>()),
      );
    }

    if (!getIt.isRegistered<ProfileRepository>()) {
      getIt.registerLazySingleton<ProfileRepository>(
        () => FirebaseProfileRepositoryImpl(
          getIt<FirebaseAuth>(),
          getIt<FirebaseFirestore>(),
          getIt<SecureSessionManager>(),
        ),
      );
    }

    if (!getIt.isRegistered<HomeCubit>()) {
      getIt.registerFactory<HomeCubit>(
        () => HomeCubit(getIt<CatalogRepository>()),
      );
    }

    if (!getIt.isRegistered<CategoriesCubit>()) {
      getIt.registerFactory<CategoriesCubit>(
        () => CategoriesCubit(getIt<CatalogRepository>()),
      );
    }

    if (!getIt.isRegistered<CatalogCubit>()) {
      getIt.registerFactory<CatalogCubit>(
        () => CatalogCubit(getIt<CatalogRepository>()),
      );
    }

    if (!getIt.isRegistered<ProductDetailsCubit>()) {
      getIt.registerFactory<ProductDetailsCubit>(
        () => ProductDetailsCubit(getIt<CatalogRepository>()),
      );
    }

    if (!getIt.isRegistered<AddressesCubit>()) {
      getIt.registerFactory<AddressesCubit>(
        () => AddressesCubit(getIt<AddressesRepository>()),
      );
    }

    if (!getIt.isRegistered<ConciergeCubit>()) {
      getIt.registerFactory<ConciergeCubit>(
        () => ConciergeCubit(getIt<CatalogRepository>()),
      );
    }

    if (!getIt.isRegistered<CartCubit>()) {
      getIt.registerLazySingleton<CartCubit>(
        () => CartCubit(getIt<CartRepository>()),
      );
    }

    if (!getIt.isRegistered<WishlistCubit>()) {
      getIt.registerLazySingleton<WishlistCubit>(
        () => WishlistCubit(getIt<WishlistRepository>()),
      );
    }

    if (!getIt.isRegistered<OrdersCubit>()) {
      getIt.registerLazySingleton<OrdersCubit>(
        () => OrdersCubit(
          getIt<OrdersRepository>(),
          getIt<SecureSessionManager>(),
          uidProvider: () => getIt<FirebaseAuth>().currentUser?.uid,
        ),
      );
    }

    if (!getIt.isRegistered<CompareCubit>()) {
      getIt.registerLazySingleton<CompareCubit>(() => CompareCubit());
    }

    AuthDi.setup();
  }
}
