import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/guest_prompt_sheet.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/compare/presentation/cubit/compare_cubit.dart';
import 'package:ecommerce_app/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class VeloraProductCard extends StatelessWidget {
  final ProductModel product;
  final bool showCompareButton;
  final double? width;

  const VeloraProductCard({
    super.key,
    required this.product,
    this.showCompareButton = false,
    this.width,
  });

  bool get _isLoggedIn => getIt<SecureSessionManager>().isLoggedIn;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final velora = context.velora;
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      width: width,
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/product/${product.id}', extra: product),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: velora.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 11,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'product-img-${product.id}',
                        child: Container(
                          color: velora.surfaceVariant,
                          child: product.imageCover.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: product.imageCover,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => Center(
                                    child: Icon(
                                      Icons.image_outlined,
                                      color: velora.textSecondary
                                          .withValues(alpha: 0.4),
                                    ),
                                  ),
                                  errorWidget: (_, __, ___) => Icon(
                                    Icons.image_not_supported_outlined,
                                    color: velora.textSecondary,
                                  ),
                                )
                              : Icon(
                                  Icons.shopping_bag_outlined,
                                  color: velora.textSecondary,
                                ),
                        ),
                      ),
                      if (product.hasDiscount)
                        PositionedDirectional(
                          top: 8,
                          start: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.error,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '-${product.discountPercentage}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: BlocBuilder<WishlistCubit, WishlistState>(
                          builder: (context, state) {
                            final isFav = state.isFavourite(product.id);
                            return InkWell(
                              onTap: () {
                                if (!_isLoggedIn) {
                                  showGuestSignInPrompt(context);
                                  return;
                                }
                                context
                                    .read<WishlistCubit>()
                                    .toggleWishlist(product);
                              },
                              borderRadius: BorderRadius.circular(99),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: velora.glassBg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 17,
                                  color:
                                      isFav ? scheme.error : scheme.onSurface,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (showCompareButton)
                        PositionedDirectional(
                          bottom: 8,
                          start: 8,
                          child: BlocBuilder<CompareCubit, CompareState>(
                            builder: (context, cmpState) {
                              final selected = cmpState.contains(product.id);
                              return InkWell(
                                onTap: () {
                                  final ok = context
                                      .read<CompareCubit>()
                                      .toggle(product);
                                  if (!ok) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Compare up to 3 products at a time',
                                          ),
                                        ),
                                      );
                                  }
                                },
                                borderRadius: BorderRadius.circular(99),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? velora.accent
                                        : velora.glassBg,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    selected
                                        ? '✓ ${l10n.compare}'
                                        : '+ ${l10n.compare}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? velora.onAccent
                                          : scheme.onSurface,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 9,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (product.brand != null)
                          Text(
                            product.brand!.name.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: velora.accent,
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                    height: 1.25,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star_rounded,
                                size: 14, color: velora.accent),
                            const SizedBox(width: 3),
                            Text(
                              '${product.ratingsAverage}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '(${product.ratingsQuantity})',
                              style: TextStyle(
                                fontSize: 10,
                                color: velora.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'EGP ${product.effectivePrice.toStringAsFixed(0)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (product.hasDiscount)
                                    Text(
                                      'EGP ${product.price.toStringAsFixed(0)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: velora.textSecondary,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                if (!_isLoggedIn) {
                                  showGuestSignInPrompt(context);
                                  return;
                                }
                                context
                                    .read<CartCubit>()
                                    .addToCart(product.id);
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: scheme.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
