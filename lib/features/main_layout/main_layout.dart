import 'dart:async';
import 'dart:ui';

import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/offline_banner.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/categories_cubit.dart';
import 'package:ecommerce_app/features/catalog/presentation/screens/categories_tab.dart';
import 'package:ecommerce_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:ecommerce_app/features/home/presentation/screens/home_tab.dart';
import 'package:ecommerce_app/features/main_layout/profile_tab/presentation/profile_tab.dart';
import 'package:ecommerce_app/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:ecommerce_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:ecommerce_app/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MainLayout extends StatefulWidget {
  final int initialIndex;

  const MainLayout({super.key, this.initialIndex = 0});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  late int _currentIndex;
  StreamSubscription<void>? _unauthSub;

  final List<Widget> _tabs = const [
    HomeTab(),
    CategoriesTab(),
    OrdersScreen(),
    ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    final session = getIt<SecureSessionManager>();
    if (session.isLoggedIn) {
      context.read<CartCubit>().loadCart();
      context.read<WishlistCubit>().loadWishlist();
      context.read<OrdersCubit>().loadOrders();
    }

    _unauthSub = session.onUnauthorized.listen((_) {
      if (!mounted) return;
      context.read<CartCubit>().reset();
      context.read<WishlistCubit>().reset();
      context.read<OrdersCubit>().reset();
      context.go('/auth/sign-in');
    });
  }

  @override
  void dispose() {
    _unauthSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeCubit>(
          create: (_) => getIt<HomeCubit>()..loadHomeData(),
        ),
        BlocProvider<CategoriesCubit>(
          create: (_) => getIt<CategoriesCubit>()..loadCategories(),
        ),
      ],
      child: BlocListener<CartCubit, CartState>(
        listenWhen: (prev, curr) =>
            curr.feedback != null && curr.feedback?.id != prev.feedback?.id,
        listener: (context, state) {
          final fb = state.feedback!;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(fb.message)));
        },
        child: Scaffold(
          extendBody: true,
          body: Column(
            children: [
              const OfflineBanner(),
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: _tabs,
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    height: 66,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: velora.glassBg,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: velora.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _GlassNavItem(
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          label: l10n.navHome,
                          selected: _currentIndex == 0,
                          scheme: scheme,
                          velora: velora,
                          onTap: () => setState(() => _currentIndex = 0),
                        ),
                        _GlassNavItem(
                          icon: Icons.grid_view_outlined,
                          activeIcon: Icons.grid_view_rounded,
                          label: l10n.navCategories,
                          selected: _currentIndex == 1,
                          scheme: scheme,
                          velora: velora,
                          onTap: () => setState(() => _currentIndex = 1),
                        ),
                        _GlassNavItem(
                          icon: Icons.inventory_2_outlined,
                          activeIcon: Icons.inventory_2_rounded,
                          label: l10n.navOrders,
                          selected: _currentIndex == 2,
                          scheme: scheme,
                          velora: velora,
                          onTap: () => setState(() => _currentIndex = 2),
                        ),
                        _GlassNavItem(
                          icon: Icons.person_outline_rounded,
                          activeIcon: Icons.person_rounded,
                          label: l10n.navProfile,
                          selected: _currentIndex == 3,
                          scheme: scheme,
                          velora: velora,
                          onTap: () => setState(() => _currentIndex = 3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final ColorScheme scheme;
  final VeloraThemeExtension velora;
  final VoidCallback onTap;

  const _GlassNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.scheme,
    required this.velora,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 16 : 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 20,
              color: selected ? scheme.onPrimary : velora.textSecondary,
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: scheme.onPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
