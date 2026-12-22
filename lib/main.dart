import 'package:bot_toast/bot_toast.dart';
import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/cubits/cart_cubit.dart';
import 'package:ecommerce_app/core/cubits/wishlist_cubit.dart';
import 'package:ecommerce_app/core/routes_manager/route_generator.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/core/service/loading_service.dart';
import 'package:ecommerce_app/core/service/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDi.setup();
  configLoading();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = getIt<SessionManager>().isLoggedIn;
    final botToastBuilder = BotToastInit();

    return MultiBlocProvider(
      providers: [
        BlocProvider<CartCubit>.value(value: getIt<CartCubit>()),
        BlocProvider<WishlistCubit>.value(value: getIt<WishlistCubit>()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(430, 932),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) => MaterialApp(
          title: 'Route E-Commerce',
          debugShowCheckedModeBanner: false,
          onGenerateRoute: RouteGenerator.getRoute,
          initialRoute: isLoggedIn ? Routes.mainRoute : Routes.signInRoute,
          navigatorObservers: [BotToastNavigatorObserver()],
          builder: EasyLoading.init(
            builder: (context, widget) => botToastBuilder(context, widget),
          ),
          navigatorKey: navigatorKey,
        ),
      ),
    );
  }
}
