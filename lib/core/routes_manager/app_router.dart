import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/features/addresses/presentation/cubit/addresses_cubit.dart';
import 'package:ecommerce_app/features/addresses/presentation/screens/addresses_screen.dart';
import 'package:ecommerce_app/features/auth/presentation/manager/auth_bloc.dart';
import 'package:ecommerce_app/features/auth/presentation/screens/change_password_screen.dart';
import 'package:ecommerce_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:ecommerce_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:ecommerce_app/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:ecommerce_app/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:ecommerce_app/features/auth/presentation/screens/verify_otp_screen.dart';
import 'package:ecommerce_app/features/cart/presentation/screens/cart_screen.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/product_details_cubit.dart';
import 'package:ecommerce_app/features/catalog/presentation/screens/catalog_screen.dart';
import 'package:ecommerce_app/features/catalog/presentation/screens/product_details_screen.dart';
import 'package:ecommerce_app/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:ecommerce_app/features/checkout/presentation/screens/stripe_webview_screen.dart';
import 'package:ecommerce_app/features/compare/presentation/screens/compare_screen.dart';
import 'package:ecommerce_app/features/concierge/presentation/cubit/concierge_cubit.dart';
import 'package:ecommerce_app/features/concierge/presentation/screens/concierge_screen.dart';
import 'package:ecommerce_app/features/main_layout/main_layout.dart';
import 'package:ecommerce_app/features/wishlist/presentation/screens/wishlist_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const MainLayout(initialIndex: 0),
      ),
      GoRoute(
        path: '/orders',
        builder: (_, __) => const MainLayout(initialIndex: 2),
      ),
      GoRoute(
        path: '/catalog',
        builder: (_, state) {
          final filter = state.extra is CatalogFilter
              ? state.extra as CatalogFilter
              : const CatalogFilter();
          return BlocProvider(
            create: (_) => getIt<CatalogCubit>()..loadInitial(filter),
            child: CatalogScreen(initialFilter: filter),
          );
        },
      ),
      GoRoute(
        path: '/product/:id',
        builder: (_, state) {
          final id = state.pathParameters['id'] ?? '';
          final initial =
              state.extra is ProductModel ? state.extra as ProductModel : null;
          return BlocProvider(
            create: (_) => getIt<ProductDetailsCubit>()
              ..loadProduct(productId: id, initialProduct: initial),
            child: const ProductDetailsScreen(),
          );
        },
      ),
      GoRoute(
        path: '/cart',
        builder: (_, __) => const CartScreen(),
      ),
      GoRoute(
        path: '/wishlist',
        builder: (_, __) => const WishlistScreen(),
      ),
      GoRoute(
        path: '/addresses',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<AddressesCubit>(),
          child: const AddressesScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<AddressesCubit>(),
          child: const CheckoutScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout/stripe',
        builder: (_, state) => StripeWebViewScreen(
          checkoutUrl: state.extra?.toString() ?? '',
        ),
      ),
      GoRoute(
        path: '/compare',
        builder: (_, __) => const CompareScreen(),
      ),
      GoRoute(
        path: '/concierge',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<ConciergeCubit>(),
          child: const ConciergeScreen(),
        ),
      ),
      GoRoute(
        path: '/auth/sign-in',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<AuthBloc>(),
          child: const SignInScreen(),
        ),
      ),
      GoRoute(
        path: '/auth/sign-up',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<AuthBloc>(),
          child: const SignUpScreen(),
        ),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<AuthBloc>(),
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: '/auth/verify-otp',
        builder: (_, state) => BlocProvider(
          create: (_) => getIt<AuthBloc>(),
          child: VerifyOtpScreen(email: state.extra?.toString() ?? ''),
        ),
      ),
      GoRoute(
        path: '/auth/reset-password',
        builder: (_, state) => BlocProvider(
          create: (_) => getIt<AuthBloc>(),
          child: ResetPasswordScreen(email: state.extra?.toString() ?? ''),
        ),
      ),
      GoRoute(
        path: '/auth/change-password',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<AuthBloc>(),
          child: const ChangePasswordScreen(),
        ),
      ),
    ],
  );
}
