import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../models/place_filter.dart';
import '../providers/places_provider.dart';

/// Bottom sheet for editing every filter + sort option. Resolves to the new
/// filter, or null when dismissed.
Future<PlaceFilter?> showFilterSheet(
  BuildContext context,
  PlaceFilter current, {
  bool showCity = true,
}) =>
    showModalBottomSheet<PlaceFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _FilterSheet(initial: current, showCity: showCity),
    );

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.showCity});

  final PlaceFilter initial;
  final bool showCity;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late PlaceFilter _f = widget.initial;

  static const _ratings = [0.0, 4.0, 4.5];

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PlacesProvider>();
    final text = Theme.of(context).textTheme;
    final count = _f.apply(provider.places).length;

    Widget section(String title, Widget child, {String? note}) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleSmall),
              const SizedBox(height: 10),
              child,
              if (note != null) ...[
                const SizedBox(height: 6),
                Text(note, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ],
          ),
        );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            child: Row(
              children: [
                Expanded(child: Text('Filters & sort', style: text.titleLarge)),
                TextButton(
                  onPressed: () => setState(
                    () => _f = PlaceFilter(
                      query: _f.query,
                      cityId: widget.showCity ? null : _f.cityId,
                    ),
                  ),
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              children: [
                if (widget.showCity)
                  section(
                    'City',
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('All cities'),
                          selected: _f.cityId == null,
                          onSelected: (_) => setState(() => _f = _f.copyWith(cityId: () => null)),
                        ),
                        for (final c in provider.cities)
                          ChoiceChip(
                            label: Text(c.name),
                            selected: _f.cityId == c.id,
                            onSelected: (_) => setState(() => _f = _f.copyWith(cityId: () => c.id)),
                          ),
                      ],
                    ),
                  ),
                section(
                  'Place type',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _f.category == null,
                        onSelected: (_) => setState(() => _f = _f.copyWith(category: () => null)),
                      ),
                      for (final c in PlaceCategory.values)
                        ChoiceChip(
                          label: Text(c == PlaceCategory.cafe ? 'Cafés' : 'Restaurants'),
                          selected: _f.category == c,
                          onSelected: (_) => setState(() => _f = _f.copyWith(category: () => c)),
                        ),
                    ],
                  ),
                ),
                section(
                  'Cuisine & style',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Any'),
                        selected: _f.tag == null,
                        onSelected: (_) => setState(() => _f = _f.copyWith(tag: () => null)),
                      ),
                      for (final t in provider.tags)
                        ChoiceChip(
                          label: Text(t),
                          selected: _f.tag == t,
                          onSelected: (_) => setState(() => _f = _f.copyWith(tag: () => t)),
                        ),
                    ],
                  ),
                ),
                section(
                  'Rating',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in _ratings)
                        ChoiceChip(
                          avatar: r == 0 ? null : const Icon(Icons.star_rounded, size: 18),
                          label: Text(r == 0 ? 'Any' : '${r.toStringAsFixed(1)}+'),
                          selected: _f.minRating == r,
                          onSelected: (_) => setState(() => _f = _f.copyWith(minRating: r)),
                        ),
                    ],
                  ),
                  note: 'Places without a verified rating are hidden when a minimum is set.',
                ),
                section(
                  'Price range',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var level = 1; level <= 4; level++)
                        FilterChip(
                          label: Text('${'\$' * level}  ${priceLevelLabel(level)}'),
                          selected: _f.priceLevels.contains(level),
                          onSelected: (on) {
                            final next = {..._f.priceLevels};
                            on ? next.add(level) : next.remove(level);
                            setState(() => _f = _f.copyWith(priceLevels: next));
                          },
                        ),
                    ],
                  ),
                  note: 'Places without a verified price range are hidden by this filter.',
                ),
                section(
                  'Sort by',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in SortOption.values)
                        ChoiceChip(
                          label: Text(s.label),
                          selected: _f.sort == s,
                          onSelected: (_) => setState(() => _f = _f.copyWith(sort: s)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(_f),
                  child: Text(count == 1 ? 'Show 1 place' : 'Show $count places'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
