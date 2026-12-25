import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/categories_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CategoriesTab extends StatelessWidget {
  const CategoriesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final velora = context.velora;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              l10n.categories,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          Expanded(
            child: BlocBuilder<CategoriesCubit, CategoriesState>(
              builder: (context, state) {
                if (state.isLoadingCategories && state.categories.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(color: velora.accent),
                  );
                }

                if (state.errorMessage != null && state.categories.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.errorMessage!),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<CategoriesCubit>().loadCategories(),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                }

                final selected = state.selectedCategory;
                return Row(
                  children: [
                    SizedBox(
                      width: 118,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 8, 110),
                        itemCount: state.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final cat = state.categories[index];
                          final active = index == state.selectedIndex;
                          return InkWell(
                            onTap: () => context
                                .read<CategoriesCubit>()
                                .selectCategory(index),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: active ? scheme.primary : scheme.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: active ? scheme.primary : velora.border,
                                ),
                              ),
                              child: Text(
                                cat.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? scheme.onPrimary
                                      : velora.textSecondary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: selected == null
                          ? const SizedBox.shrink()
                          : CustomScrollView(
                              slivers: [
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(8, 4, 16, 14),
                                    child: InkWell(
                                      onTap: () => context.push(
                                        '/catalog',
                                        extra: CatalogFilter(
                                          title: selected.name,
                                          categoryId: selected.id,
                                        ),
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(18),
                                        child: SizedBox(
                                          height: 132,
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              CachedNetworkImage(
                                                imageUrl: selected.image,
                                                fit: BoxFit.cover,
                                                errorWidget: (_, __, ___) =>
                                                    Container(
                                                  color: velora.surfaceVariant,
                                                ),
                                              ),
                                              Container(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.bottomLeft,
                                                    end: Alignment.topRight,
                                                    colors: [
                                                      Colors.black
                                                          .withValues(alpha: 0.78),
                                                      Colors.black
                                                          .withValues(alpha: 0.2),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(14),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    Text(
                                                      selected.name,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 18,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Text(
                                                      l10n.exploreCollection,
                                                      style: const TextStyle(
                                                        color: Color(0xFFD4A017),
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (state.isLoadingSubCategories)
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 32),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: velora.accent,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  SliverPadding(
                                    padding: const EdgeInsets.fromLTRB(
                                      8,
                                      0,
                                      16,
                                      110,
                                    ),
                                    sliver: SliverGrid(
                                      delegate: SliverChildBuilderDelegate(
                                        childCount: state.subCategories.length,
                                        (context, index) {
                                          final sub =
                                              state.subCategories[index];
                                          return InkWell(
                                            onTap: () => context.push(
                                              '/catalog',
                                              extra: CatalogFilter(
                                                title: sub.name,
                                                categoryId: selected.id,
                                                subCategoryId: sub.id,
                                              ),
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            child: Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: scheme.surface,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: velora.border,
                                                ),
                                              ),
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.category_outlined,
                                                    color: velora.accent,
                                                    size: 24,
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    sub.name,
                                                    maxLines: 2,
                                                    textAlign: TextAlign.center,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 10,
                                        mainAxisSpacing: 10,
                                        childAspectRatio: 1.15,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
