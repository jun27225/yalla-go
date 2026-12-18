import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../models/place_filter.dart';
import '../navigation/routes.dart';
import '../providers/places_provider.dart';
import '../widgets/common.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/place_cards.dart';

/// Screen 7 – places in the selected city with quick search, type filter and sort.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlacesProvider>();
    if (!provider.loaded) return const Center(child: CircularProgressIndicator());

    final filter = provider.exploreFilter;
    final results = provider.explorePlaces;
    final city = provider.cityById(filter.cityId);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    void update(PlaceFilter f) => context.read<PlacesProvider>().setExploreFilter(f);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Explore', style: text.headlineMedium),
                        const SizedBox(height: 2),
                        Text(
                          city == null ? 'Restaurants & cafés across Egypt' : 'Restaurants & cafés in ${city.name}',
                          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'All cities',
                    onPressed: () => openCities(context),
                    icon: const Icon(Icons.map_outlined),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      textInputAction: TextInputAction.search,
                      onChanged: (q) => update(filter.copyWith(query: q)),
                      decoration: InputDecoration(
                        hintText: 'Search by name or cuisine',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _search.clear();
                                  update(filter.copyWith(query: ''));
                                },
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Badge(
                    isLabelVisible: filter.activeCount > 0,
                    label: Text('${filter.activeCount}'),
                    child: IconButton.filledTonal(
                      tooltip: 'Filters',
                      style: IconButton.styleFrom(minimumSize: const Size(50, 50)),
                      onPressed: () async {
                        final next = await showFilterSheet(context, filter);
                        if (next != null) update(next);
                      },
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                children: [
                  _chip('All cities', filter.cityId == null, () => update(filter.copyWith(cityId: () => null))),
                  for (final c in provider.cities)
                    _chip(c.name, filter.cityId == c.id, () => update(filter.copyWith(cityId: () => c.id))),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final (label, value) in const <(String, PlaceCategory?)>[
                            ('All types', null),
                            ('Restaurants', PlaceCategory.restaurant),
                            ('Cafés', PlaceCategory.cafe),
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(label),
                                selected: filter.category == value,
                                showCheckmark: false,
                                avatar: value == null ? null : Icon(categoryIcon(value), size: 18),
                                onSelected: (_) => update(filter.copyWith(category: () => value)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  PopupMenuButton<SortOption>(
                    tooltip: 'Sort',
                    initialValue: filter.sort,
                    onSelected: (s) => update(filter.copyWith(sort: s)),
                    itemBuilder: (_) => [
                      for (final s in SortOption.values) PopupMenuItem(value: s, child: Text(s.label)),
                    ],
                    icon: const Icon(Icons.swap_vert_rounded),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                '${results.length} ${results.length == 1 ? 'place' : 'places'} · ${filter.sort.label}',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
          if (results.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No places found',
                message: 'Try another city or loosen your filters.',
                actionLabel: 'Clear filters',
                onAction: () {
                  _search.clear();
                  update(const PlaceFilter());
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

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
      );
}
