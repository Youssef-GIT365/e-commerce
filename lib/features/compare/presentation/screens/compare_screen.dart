import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/service/secure_session_manager.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/guest_prompt_sheet.dart';
import 'package:ecommerce_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:ecommerce_app/features/compare/presentation/cubit/compare_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.compareProducts),
        actions: [
          IconButton(
            onPressed: () => context.read<CompareCubit>().clear(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: BlocBuilder<CompareCubit, CompareState>(
        builder: (context, state) {
          if (state.products.length < 2) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.compare_arrows_rounded,
                        size: 60, color: velora.textSecondary),
                    const SizedBox(height: 12),
                    Text(
                      l10n.compareEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: velora.textSecondary),
                    ),
                  ],
                ),
              ),
            );
          }

          final bestPriceId = state.bestPriceProductId;
          final topRatedId = state.topRatedProductId;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                border: TableBorder.all(
                  color: velora.border,
                  borderRadius: BorderRadius.circular(14),
                ),
                columns: [
                  const DataColumn(label: Text('')),
                  ...state.products.map(
                    (p) => DataColumn(
                      label: SizedBox(
                        width: 130,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: p.imageCover,
                                height: 34,
                                width: 34,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) =>
                                    const Icon(Icons.image_outlined),
                              ),
                            ),
                            Text(
                              p.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                rows: [
                  DataRow(cells: [
                    const DataCell(Text('Price')),
                    ...state.products.map(
                      (p) => DataCell(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EGP ${p.effectivePrice.toStringAsFixed(0)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            if (p.id == bestPriceId)
                              Text(
                                l10n.bestPrice,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: velora.success,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ]),
                  DataRow(cells: [
                    const DataCell(Text('Rating')),
                    ...state.products.map(
                      (p) => DataCell(
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.star_rounded,
                                    size: 14, color: velora.accent),
                                Text(' ${p.ratingsAverage}'),
                              ],
                            ),
                            if (p.id == topRatedId)
                              Text(
                                l10n.topRated,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: velora.success,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ]),
                  DataRow(cells: [
                    const DataCell(Text('Stock')),
                    ...state.products
                        .map((p) => DataCell(Text('${p.quantity}'))),
                  ]),
                  DataRow(cells: [
                    const DataCell(Text('Action')),
                    ...state.products.map(
                      (p) => DataCell(
                        FilledButton(
                          onPressed: () {
                            if (!getIt<SecureSessionManager>().isLoggedIn) {
                              showGuestSignInPrompt(context);
                              return;
                            }
                            context.read<CartCubit>().addToCart(p.id);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.primary,
                            foregroundColor: scheme.onPrimary,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: Text(
                            l10n.addToCart,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
