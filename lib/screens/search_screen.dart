import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../models/place_filter.dart';
import '../providers/places_provider.dart';
import '../widgets/common.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/place_cards.dart';

/// Screen 8 – search by name with filters (city, type, cuisine, rating, price)
/// and sorting.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialFilter = const PlaceFilter()});

  final PlaceFilter initialFilter;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late PlaceFilter _filter = widget.initialFilter;
  late final _controller = TextEditingController(text: widget.initialFilter.query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _set(PlaceFilter f) => setState(() => _filter = f);

  Future<void> _openFilters() async {
    final next = await showFilterSheet(context, _filter);
    if (next != null) _set(next);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlacesProvider>();
    final results = _filter.apply(provider.places);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    final active = <(String, PlaceFilter)>[
      if (_filter.cityId != null)
        (provider.cityName(_filter.cityId!), _filter.copyWith(cityId: () => null)),
      if (_filter.category != null)
        (_filter.category == PlaceCategory.cafe ? 'Cafés' : 'Restaurants', _filter.copyWith(category: () => null)),
      if (_filter.tag != null) (_filter.tag!, _filter.copyWith(tag: () => null)),
      if (_filter.minRating > 0) ('${_filter.minRating.toStringAsFixed(1)}+ ★', _filter.copyWith(minRating: 0)),
      if (_filter.priceLevels.isNotEmpty)
        (
          (_filter.priceLevels.toList()..sort()).map((l) => '\$' * l).join(', '),
          _filter.copyWith(priceLevels: const {})
        ),
      if (_filter.sort != SortOption.recommended)
        (_filter.sort.label, _filter.copyWith(sort: SortOption.recommended)),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextField(
            controller: _controller,
            autofocus: widget.initialFilter.activeCount == 0,
            textInputAction: TextInputAction.search,
            onChanged: (q) => _set(_filter.copyWith(query: q)),
            decoration: InputDecoration(
              hintText: 'Restaurant or café name',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _controller.clear();
                        _set(_filter.copyWith(query: ''));
                      },
                    ),
            ),
          ),
        ),
        actions: [
          Badge(
            isLabelVisible: _filter.activeCount > 0,
            label: Text('${_filter.activeCount}'),
            offset: const Offset(-4, 4),
            child: IconButton(
              tooltip: 'Filters',
              onPressed: _openFilters,
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('Filters'),
                      onPressed: _openFilters,
                    ),
                  ),
                  for (final (label, without) in active)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InputChip(
                        label: Text(label),
                        selected: true,
                        showCheckmark: false,
                        onDeleted: () => _set(without),
                        deleteButtonTooltipMessage: 'Remove $label',
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Text(
                '${results.length} ${results.length == 1 ? 'result' : 'results'}',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
          if (results.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matches',
                message: 'We couldn\'t find a place matching your search. Try a different name or fewer filters.',
                actionLabel: 'Reset search',
                onAction: () {
                  _controller.clear();
                  _set(const PlaceFilter());
                },
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: results.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (_, i) => PlaceCard(place: results[i]),
              ),
            ),
        ],
      ),
    );
  }
}
