import 'package:ecommerce_app/core/theme/app_theme.dart';
import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:ecommerce_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class FilterSortSheet extends StatefulWidget {
  final CatalogFilter initialFilter;
  final ValueChanged<CatalogFilter> onApply;

  const FilterSortSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  @override
  State<FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<FilterSortSheet> {
  String? _sort;
  double _maxPrice = 50000;

  @override
  void initState() {
    super.initState();
    _sort = widget.initialFilter.sort;
    _maxPrice = widget.initialFilter.maxPrice ?? 50000;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final velora = context.velora;

    final sortOptions = <(String, String)>[
      ('-sold', l10n.sortPopular),
      ('price', l10n.sortPriceLow),
      ('-price', l10n.sortPriceHigh),
      ('-ratingsAverage', l10n.sortTopRated),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: velora.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.filterAndSort,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.close),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.sortBy,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: velora.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sortOptions.map((opt) {
                final selected = _sort == opt.$1;
                return ChoiceChip(
                  label: Text(opt.$2),
                  selected: selected,
                  onSelected: (_) => setState(() => _sort = opt.$1),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.maxPrice,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: velora.textSecondary,
                  ),
                ),
                Text(
                  'EGP ${_maxPrice.round()}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            Slider(
              min: 200,
              max: 50000,
              divisions: 100,
              value: _maxPrice.clamp(200, 50000),
              activeColor: velora.accent,
              onChanged: (v) => setState(() => _maxPrice = v),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onApply(
                        widget.initialFilter.copyWith(
                          clearSort: true,
                          clearPrice: true,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(l10n.reset),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onApply(
                        widget.initialFilter.copyWith(
                          sort: _sort,
                          maxPrice: _maxPrice < 50000 ? _maxPrice : null,
                        ),
                      );
                    },
                    child: Text(l10n.applyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
