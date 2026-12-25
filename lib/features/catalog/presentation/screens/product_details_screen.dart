import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/guest_prompt_sheet.dart';
import 'package:ecommerce_app/core/widget/velora_product_card.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/product_details_cubit.dart';
import 'package:ecommerce_app/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:readmore/readmore.dart';
import 'package:share_plus/share_plus.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  int _activeImage = 0;
  String _selectedSize = '42';

  bool get _isLoggedIn => getIt<SecureSessionManager>().isLoggedIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) {
        if (state.isLoading && state.product == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: CircularProgressIndicator(color: velora.accent),
            ),
          );
        }

        final product = state.product;
        if (product == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.productDetails)),
            body: Center(child: Text(state.errorMessage ?? l10n.noProductsFound)),
          );
        }

        final gallery = product.galleryImages;
        final totalPrice = product.effectivePrice * _quantity;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 340,
                pinned: true,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: velora.glassBg,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_rounded,
                          color: scheme.onSurface),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                actions: [
                  CircleAvatar(
                    backgroundColor: velora.glassBg,
                    child: IconButton(
                      icon: Icon(Icons.share_outlined,
                          color: scheme.onSurface, size: 20),
                      onPressed: () => Share.share(
                        '${l10n.shareProduct(product.title)}\nhttps://velora.app/product/${product.id}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  BlocBuilder<WishlistCubit, WishlistState>(
                    builder: (context, wState) {
                      final isFav = wState.isFavourite(product.id);
                      return CircleAvatar(
                        backgroundColor: velora.glassBg,
                        child: IconButton(
                          icon: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav ? scheme.error : scheme.onSurface,
                            size: 20,
                          ),
                          onPressed: () {
                            if (!_isLoggedIn) {
                              showGuestSignInPrompt(context);
                              return;
                            }
                            context
                                .read<WishlistCubit>()
                                .toggleWishlist(product);
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      PageView.builder(
                        itemCount: gallery.isEmpty ? 1 : gallery.length,
                        onPageChanged: (i) => setState(() => _activeImage = i),
                        itemBuilder: (_, index) {
                          final url = gallery.isEmpty ? '' : gallery[index];
                          final img = CachedNetworkImage(
                            imageUrl: url,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(
                              color: velora.surfaceVariant,
                              child: const Icon(Icons.image_not_supported),
                            ),
                          );
                          return index == 0
                              ? Hero(
                                  tag: 'product-img-${product.id}',
                                  child: img,
                                )
                              : img;
                        },
                      ),
                      if (gallery.length > 1)
                        Positioned(
                          bottom: 14,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              gallery.length,
                              (i) => AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                width: _activeImage == i ? 22 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: _activeImage == i
                                      ? velora.accent
                                      : Colors.white.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (product.brand != null)
                            Text(
                              product.brand!.name.toUpperCase(),
                              style: TextStyle(
                                color: velora.accent,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                fontSize: 12,
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (product.quantity > 0
                                      ? velora.success
                                      : scheme.error)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              product.quantity > 0
                                  ? '${l10n.inStock} (${product.quantity})'
                                  : l10n.outOfStock,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: product.quantity > 0
                                    ? velora.success
                                    : scheme.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.star_rounded,
                                  color: velora.accent, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                '${product.ratingsAverage}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                ' (${product.ratingsQuantity})',
                                style: TextStyle(color: velora.textSecondary),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                'EGP ${product.effectivePrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (product.hasDiscount) ...[
                                const SizedBox(width: 8),
                                Text(
                                  'EGP ${product.price.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: velora.textSecondary,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      if (product.isFashionItem) ...[
                        const SizedBox(height: 20),
                        Text(
                          l10n.selectSize,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: ['39', '40', '41', '42', '43', '44']
                              .map((s) => ChoiceChip(
                                    label: Text(s),
                                    selected: _selectedSize == s,
                                    onSelected: (_) =>
                                        setState(() => _selectedSize = s),
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        l10n.productDetails,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      ReadMoreText(
                        product.description,
                        trimLines: 3,
                        trimMode: TrimMode.Line,
                        colorClickableText: velora.accent,
                        style: TextStyle(
                          color: velora.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      if (state.similarProducts.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Text(
                          l10n.similarProducts,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 250,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.similarProducts.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, i) => VeloraProductCard(
                              product: state.similarProducts[i],
                              width: 168,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: velora.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.totalPrice,
                        style: TextStyle(
                          fontSize: 11,
                          color: velora.textSecondary,
                        ),
                      ),
                      Text(
                        'EGP ${totalPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: velora.surfaceVariant,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            if (_quantity > 1) setState(() => _quantity--);
                          },
                          icon: const Icon(Icons.remove_rounded, size: 18),
                        ),
                        Text(
                          '$_quantity',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() => _quantity++),
                          icon: const Icon(Icons.add_rounded, size: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (!_isLoggedIn) {
                          showGuestSignInPrompt(context);
                          return;
                        }
                        context
                            .read<CartCubit>()
                            .addToCart(product.id, quantity: _quantity);
                      },
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: Text(l10n.addToCart),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
