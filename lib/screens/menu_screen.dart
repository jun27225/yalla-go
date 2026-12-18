import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../providers/places_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_image.dart';
import '../widgets/common.dart';
import 'place_details_screen.dart' show openExternal;

/// Screen 10 – menu grouped into category tabs with descriptions and prices.
/// Only menus copied from a place's own published menu are shown; otherwise the
/// screen explains that and links to the official menu page when there is one.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    final place = context.watch<PlacesProvider>().placeById(placeId);
    if (place == null || place.menu.isEmpty) {
      final menuUrl = place?.menuUrl ?? place?.website;
      return Scaffold(
        appBar: AppBar(title: const Text('Menu')),
        body: EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Menu not added yet',
          message: menuUrl != null
              ? 'Yalla Go only lists prices that could be checked. See the latest menu on the place\'s own page.'
              : 'Yalla Go only lists prices that could be checked, and this place has no published menu yet.',
          actionLabel: menuUrl != null ? 'Open official menu' : null,
          onAction: menuUrl == null
              ? null
              : () => openExternal(context, Uri.parse(menuUrl), 'Could not open the menu page'),
        ),
      );
    }

    final categories = place.menuCategories;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final note = [
      if (place.menuNote != null) place.menuNote!,
      if (place.menuCheckedOn != null)
        'Copied from the official menu on ${formatIsoDate(place.menuCheckedOn)}; prices may have changed.',
    ].join(' ');

    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Menu'),
              Text(place.name, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final c in categories) Tab(text: c)],
          ),
        ),
        body: Column(
          children: [
            if (note.isNotEmpty)
              Container(
                width: double.infinity,
                color: scheme.secondaryContainer,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(note, style: text.bodySmall?.copyWith(color: scheme.onSecondaryContainer)),
              ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final c in categories)
                    Builder(builder: (context) {
                      final items = place.menu.where((m) => m.category == c).toList();
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _MenuItemTile(item: items[i]),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  const _MenuItemTile({required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: AppImage(
                path: item.image,
                icon: item.isDrink ? Icons.local_drink_rounded : Icons.lunch_dining_rounded,
                iconSize: 26,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: text.titleSmall),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      'EGP ${formatPrice(item.price)}',
                      style: text.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 230 → "230", 12.5 → "12.50".
String formatPrice(num price) =>
    price == price.roundToDouble() ? price.toInt().toString() : price.toStringAsFixed(2);
