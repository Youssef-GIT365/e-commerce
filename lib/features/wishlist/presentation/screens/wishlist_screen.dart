import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/velora_product_card.dart';
import 'package:ecommerce_app/features/wishlist/presentation/cubit/wishlist_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.wishlist)),
      body: BlocBuilder<WishlistCubit, WishlistState>(
        builder: (context, state) {
          if (state.isLoading && state.items.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: velora.accent),
            );
          }

          if (state.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_border_rounded,
                        size: 64, color: velora.textSecondary),
                    const SizedBox(height: 14),
                    Text(
                      l10n.emptyWishlistTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.emptyWishlistSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: velora.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: velora.accent,
            onRefresh: () => context.read<WishlistCubit>().loadWishlist(),
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.66,
              ),
              itemBuilder: (_, index) =>
                  VeloraProductCard(product: state.items[index]),
            ),
          );
        },
      ),
    );
  }
}
