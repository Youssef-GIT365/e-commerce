import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/core/widget/product_shimmer_grid.dart';
import 'package:ecommerce_app/core/widget/velora_product_card.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:ecommerce_app/features/catalog/presentation/widgets/filter_sort_sheet.dart';
import 'package:ecommerce_app/features/compare/presentation/cubit/compare_cubit.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CatalogScreen extends StatefulWidget {
  final CatalogFilter initialFilter;

  const CatalogScreen({
    super.key,
    this.initialFilter = const CatalogFilter(),
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _scrollController = ScrollController();
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.initialFilter.searchQuery ?? '');
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (current >= max - 280) {
      context.read<CatalogCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openFilters(CatalogFilter current) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FilterSortSheet(
        initialFilter: current,
        onApply: (updated) => context.read<CatalogCubit>().applyFilter(updated),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialFilter.title ?? l10n.catalog),
        actions: [
          BlocBuilder<CompareCubit, CompareState>(
            builder: (context, cmpState) {
              return IconButton(
                tooltip: l10n.compareProducts,
                onPressed: () => context.push('/compare'),
                icon: Badge(
                  isLabelVisible: cmpState.products.isNotEmpty,
                  label: Text('${cmpState.products.length}'),
                  backgroundColor: velora.accent,
                  child: const Icon(Icons.compare_arrows_rounded),
                ),
              );
            },
          ),
          BlocBuilder<CatalogCubit, CatalogState>(
            builder: (context, state) => IconButton(
              tooltip: l10n.filterAndSort,
              onPressed: () => _openFilters(state.filter),
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (q) => context.read<CatalogCubit>().searchDebounced(q),
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context.read<CatalogCubit>().searchDebounced('');
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<CatalogCubit, CatalogState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const ProductShimmerGrid();
                }

                if (state.errorMessage != null && state.products.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(state.errorMessage!, textAlign: TextAlign.center),
                          const SizedBox(height: 14),
                          ElevatedButton(
                            onPressed: () => context
                                .read<CatalogCubit>()
                                .loadInitial(state.filter),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state.products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 56,
                          color: velora.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        Text(l10n.noProductsFound),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: velora.accent,
                  onRefresh: () =>
                      context.read<CatalogCubit>().loadInitial(state.filter),
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            childCount: state.products.length,
                            (context, index) => VeloraProductCard(
                              product: state.products[index],
                              showCompareButton: true,
                            ),
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.66,
                          ),
                        ),
                      ),
                      if (state.isLoadingMore)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: velora.accent,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
