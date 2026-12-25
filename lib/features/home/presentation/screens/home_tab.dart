import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/product_shimmer_grid.dart';
import 'package:ecommerce_app/core/widget/velora_logo.dart';
import 'package:ecommerce_app/core/widget/velora_product_card.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;
    final isGuest = !getIt<SecureSessionManager>().isLoggedIn;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: velora.accent,
        onRefresh: () => context.read<HomeCubit>().loadHomeData(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const VeloraLogo(size: 36),
                    Row(
                      children: [
                        _HeaderIconButton(
                          icon: Icons.auto_awesome_rounded,
                          iconColor: velora.accent,
                          tooltip: l10n.aiConcierge,
                          onTap: () => context.push('/concierge'),
                        ),
                        const SizedBox(width: 8),
                        _HeaderIconButton(
                          icon: Icons.favorite_border_rounded,
                          tooltip: l10n.wishlist,
                          onTap: () => context.push('/wishlist'),
                        ),
                        const SizedBox(width: 8),
                        BlocBuilder<CartCubit, CartState>(
                          builder: (context, cartState) {
                            final count = cartState.cart.numOfCartItems;
                            return _HeaderIconButton(
                              icon: Icons.shopping_bag_outlined,
                              badgeCount: count,
                              tooltip: l10n.shoppingCart,
                              onTap: () => context.push('/cart'),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isGuest)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: velora.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: velora.accent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.guestBannerTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              l10n.guestBannerSubtitle,
                              style: TextStyle(
                                fontSize: 11,
                                color: velora.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => context.push('/auth/sign-in'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        child: Text(
                          l10n.signIn,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                child: InkWell(
                  onTap: () => context.push(
                    '/catalog',
                    extra: CatalogFilter(title: l10n.catalog),
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: velora.border),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded,
                            color: velora.textSecondary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.searchHint,
                            style: TextStyle(
                              color: velora.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Icon(Icons.tune_rounded,
                            color: scheme.onSurface, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1C1917),
                      Color(0xFF2E261F),
                      Color(0xFF5C3D12),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        l10n.heroBadge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.heroTitle,
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                color: Colors.white,
                                height: 1.1,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.heroSubtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push(
                        '/catalog',
                        extra: CatalogFilter(title: l10n.catalog),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD4A017),
                        foregroundColor: const Color(0xFF0C0A09),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: Text(
                        l10n.exploreCollection,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state.isLoading && state.products.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: ProductShimmerGrid(
                      itemCount: 4,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                    ),
                  );
                }

                if (state.errorMessage != null && state.products.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.wifi_off_rounded,
                              size: 48, color: velora.textSecondary),
                          const SizedBox(height: 12),
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<HomeCubit>().loadHomeData(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildListDelegate([
                    if (state.categories.isNotEmpty) ...[
                      _SectionHeader(
                        title: l10n.categories,
                        actionLabel: l10n.seeAll,
                        onAction: () => context.push(
                          '/catalog',
                          extra: CatalogFilter(title: l10n.catalog),
                        ),
                      ),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: state.categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = state.categories[index];
                            return ActionChip(
                              label: Text(cat.name),
                              backgroundColor: scheme.surface,
                              side: BorderSide(color: velora.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                              onPressed: () => context.push(
                                '/catalog',
                                extra: CatalogFilter(
                                  title: cat.name,
                                  categoryId: cat.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (state.recentlyViewed.isNotEmpty) ...[
                      _SectionHeader(
                        title: l10n.recentlyViewed,
                      ),
                      SizedBox(
                        height: 250,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: state.recentlyViewed.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) => VeloraProductCard(
                            product: state.recentlyViewed[index],
                            width: 170,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (state.brands.isNotEmpty) ...[
                      _SectionHeader(title: l10n.brands),
                      SizedBox(
                        height: 76,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: state.brands.take(12).length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final brand = state.brands[index];
                            return InkWell(
                              onTap: () => context.push(
                                '/catalog',
                                extra: CatalogFilter(
                                  title: brand.name,
                                  brandId: brand.id,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 104,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: velora.border),
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: brand.image,
                                  fit: BoxFit.contain,
                                  errorWidget: (_, __, ___) => Center(
                                    child: Text(
                                      brand.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    if (state.products.isNotEmpty) ...[
                      _SectionHeader(
                        title: l10n.curatedForYou,
                        actionLabel: l10n.seeAll,
                        onAction: () => context.push(
                          '/catalog',
                          extra: CatalogFilter(
                            title: l10n.curatedForYou,
                            sort: '-sold',
                          ),
                        ),
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                        itemCount: state.products.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.66,
                        ),
                        itemBuilder: (context, index) => VeloraProductCard(
                          product: state.products[index],
                        ),
                      ),
                    ],
                  ]),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final int badgeCount;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final velora = context.velora;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: velora.border),
          ),
          child: Center(
            child: Badge(
              isLabelVisible: badgeCount > 0,
              label: Text('$badgeCount'),
              backgroundColor: velora.accent,
              textColor: velora.onAccent,
              child: Icon(icon, size: 20, color: iconColor ?? scheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final velora = context.velora;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: TextStyle(
                  color: velora.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
