import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/connectivity/connectivity_cubit.dart';
import 'package:ecommerce_app/core/routes_manager/app_router.dart';
import 'package:ecommerce_app/core/settings/settings_cubit.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/compare/presentation/cubit/compare_cubit.dart';
import 'package:ecommerce_app/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:ecommerce_app/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:ecommerce_app/firebase_options.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AppDi.setup();
  runApp(const VeloraApp());
}

class VeloraApp extends StatelessWidget {
  const VeloraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>.value(value: getIt<SettingsCubit>()),
        BlocProvider<ConnectivityCubit>.value(
          value: getIt<ConnectivityCubit>(),
        ),
        BlocProvider<CartCubit>.value(value: getIt<CartCubit>()),
        BlocProvider<WishlistCubit>.value(value: getIt<WishlistCubit>()),
        BlocProvider<OrdersCubit>.value(value: getIt<OrdersCubit>()),
        BlocProvider<CompareCubit>.value(value: getIt<CompareCubit>()),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          return MaterialApp.router(
            title: 'Velora',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(isArabic: settings.isArabic),
            darkTheme: AppTheme.dark(isArabic: settings.isArabic),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
