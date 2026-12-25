import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CartCubit>().loadCart();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shoppingCart),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.cart.products.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: l10n.clearCart,
                onPressed: () => context.read<CartCubit>().clearCart(),
                icon: const Icon(Icons.delete_sweep_outlined),
              );
            },
          ),
        ],
      ),
      body: BlocConsumer<CartCubit, CartState>(
        listenWhen: (prev, curr) =>
            curr.feedback != null && curr.feedback?.id != prev.feedback?.id,
        listener: (context, state) {
          final fb = state.feedback!;
          final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
          if (fb.type == CartFeedbackType.removedWithUndo &&
              fb.undoProductId != null) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(l10n.itemRemoved),
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: () => context.read<CartCubit>().addToCart(
                        fb.undoProductId!,
                        quantity: fb.undoCount ?? 1,
                      ),
                ),
              ),
            );
          } else {
            messenger.showSnackBar(SnackBar(content: Text(fb.message)));
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.cart.products.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: velora.accent),
            );
          }

          if (state.cart.products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_bag_outlined,
                        size: 64, color: velora.textSecondary),
                    const SizedBox(height: 14),
                    Text(
                      l10n.emptyCartTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.emptyCartSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: velora.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => context.push('/catalog'),
                      child: Text(l10n.exploreCollection),
                    ),
                  ],
                ),
              ),
            );
          }

          return Stack(
            children: [
              Column(
                children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: velora.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                state.hasFreeShipping
                                    ? l10n.freeShippingUnlocked
                                    : l10n.freeShippingRemaining(
                                        state.remainingForFreeShipping
                                            .toStringAsFixed(0),
                                      ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${(state.freeShippingProgress * 100).round()}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: state.hasFreeShipping
                                    ? velora.success
                                    : velora.accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: state.freeShippingProgress,
                            minHeight: 6,
                            backgroundColor: velora.surfaceVariant,
                            valueColor: AlwaysStoppedAnimation(
                              state.hasFreeShipping
                                  ? velora.success
                                  : velora.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      color: velora.accent,
                      onRefresh: () => context.read<CartCubit>().loadCart(),
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: state.cart.products.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = state.cart.products[index];
                          return Dismissible(
                            key: ValueKey(item.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => context
                                .read<CartCubit>()
                                .removeItem(item.product.id),
                            background: Container(
                              alignment: AlignmentDirectional.centerEnd,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              decoration: BoxDecoration(
                                color: scheme.error,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.delete_outline,
                                  color: Colors.white),
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: scheme.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: velora.border),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: CachedNetworkImage(
                                      imageUrl: item.product.imageCover,
                                      width: 78,
                                      height: 78,
                                      fit: BoxFit.cover,
                                      errorWidget: (_, __, ___) => Container(
                                        width: 78,
                                        height: 78,
                                        color: velora.surfaceVariant,
                                        child: const Icon(Icons.image_outlined),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.product.title,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: () => context
                                                  .read<CartCubit>()
                                                  .removeItem(item.product.id),
                                              icon: Icon(
                                                Icons.delete_outline_rounded,
                                                size: 19,
                                                color: velora.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'EGP ${(item.price * item.count).toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Container(
                                              decoration: BoxDecoration(
                                                color: velora.surfaceVariant,
                                                borderRadius:
                                                    BorderRadius.circular(99),
                                              ),
                                              child: Row(
                                                children: [
                                                  IconButton(
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    onPressed: () => context
                                                        .read<CartCubit>()
                                                        .updateQuantity(
                                                          item.product.id,
                                                          item.count - 1,
                                                        ),
                                                    icon: const Icon(
                                                      Icons.remove_rounded,
                                                      size: 16,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${item.count}',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  IconButton(
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    onPressed: () => context
                                                        .read<CartCubit>()
                                                        .updateQuantity(
                                                          item.product.id,
                                                          item.count + 1,
                                                        ),
                                                    icon: const Icon(
                                                      Icons.add_rounded,
                                                      size: 16,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      border: Border(top: BorderSide(color: velora.border)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(l10n.total,
                                  style: TextStyle(color: velora.textSecondary)),
                              Text(
                                'EGP ${state.cart.totalCartPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => context.push('/checkout'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: velora.accent,
                              foregroundColor: velora.onAccent,
                            ),
                            child: Text(l10n.proceedToCheckout),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (state.isUpdating)
                Container(
                  color: Colors.black.withValues(alpha: 0.12),
                  child: Center(
                    child: CircularProgressIndicator(color: velora.accent),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
