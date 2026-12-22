import 'package:ecommerce_app/core/cubits/products_cubit.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/features/auth/presentation/manager/auth_bloc.dart';
import 'package:ecommerce_app/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:ecommerce_app/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:ecommerce_app/features/cart/screens/cart_screen.dart';
import 'package:ecommerce_app/features/main_layout/main_layout.dart';
import 'package:ecommerce_app/features/product_details/presentation/screen/product_details.dart';
import 'package:ecommerce_app/features/products_screen/presentation/screens/products_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.cartRoute:
        return MaterialPageRoute(builder: (_) => const CartScreen());

      case Routes.mainRoute:
        return MaterialPageRoute(builder: (_) => const MainLayout());

      case Routes.productsScreenRoute:
        final args = settings.arguments is ProductsScreenArgs
            ? settings.arguments as ProductsScreenArgs
            : const ProductsScreenArgs();
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (_) => GetIt.I<ProductsCubit>()
              ..loadProducts(
                categoryId: args.categoryId,
                brandId: args.brandId,
                searchQuery: args.searchQuery,
              ),
            child: ProductsScreen(args: args),
          ),
        );

      case Routes.productDetails:
        final product = settings.arguments is ProductModel
            ? settings.arguments as ProductModel
            : null;
        return MaterialPageRoute(
          builder: (_) => ProductDetails(product: product),
        );

      case Routes.signInRoute:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => GetIt.I<AuthBloc>(),
            child: const SignInScreen(),
          ),
        );

      case Routes.signUpRoute:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => GetIt.I<AuthBloc>(),
            child: const SignUpScreen(),
          ),
        );

      default:
        return unDefinedRoute();
    }
  }

  static Route<dynamic> unDefinedRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text('No Route Found'),
        ),
        body: const Center(child: Text('No Route Found')),
      ),
    );
  }
}
