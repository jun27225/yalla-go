import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../models/place_filter.dart';
import '../navigation/routes.dart';
import '../providers/navigation_provider.dart';
import '../providers/places_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_image.dart';
import '../widgets/city_card.dart';
import '../widgets/common.dart';
import '../widgets/place_cards.dart';

/// Screen 5 – welcome, search, categories, cities, popular, top-rated and
/// recently viewed places.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlacesProvider>();
    final user = context.watch<UserProvider>();

    if (!places.loaded) return const Center(child: CircularProgressIndicator());

    final recent = places.placesByIds(user.recentIds);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Header(name: user.displayName, avatarPath: user.avatarPath),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: SearchBarButton(onTap: () => openSearch(context)),
            ),
          ),
          const SliverToBoxAdapter(child: SectionHeader(title: 'Categories')),
          SliverToBoxAdapter(child: _Categories(tags: places.tags)),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Featured cities',
              actionLabel: 'See all',
              onAction: () => openCities(context),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 130,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: places.cities.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) => SizedBox(
                  width: 120,
                  child: CityCard(city: places.cities[i]),
                ),
              ),
            ),
          ),
          if (recent.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Recently viewed',
                actionLabel: 'Clear',
                onAction: () => context.read<UserProvider>().clearRecent(),
              ),
            ),
            SliverToBoxAdapter(child: _RecentStrip(places: recent)),
          ],
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Featured spots',
              actionLabel: 'Explore',
              onAction: () {
                context.read<PlacesProvider>().selectCity(null);
                context.read<NavigationProvider>().goTo(AppTab.explore);
              },
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 250,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: places.popular.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, i) =>
                    PlaceCarouselCard(place: places.popular[i]),
              ),
            ),
          ),
          if (places.topRated().isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Top rated',
                actionLabel: 'See all',
                onAction: () => openSearch(
                  context,
                  initial: const PlaceFilter(sort: SortOption.ratingHighToLow),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: places.topRated().length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) =>
                    PlaceListTile(place: places.topRated()[i], rank: i + 1),
              ),
            ),
          ] else
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.avatarPath});

  final String name;
  final String? avatarPath;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_greeting, $name 👋',
                  style: text.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Where to today?', style: text.headlineMedium),
              ],
            ),
          ),
          GestureDetector(
            onTap: () =>
                context.read<NavigationProvider>().goTo(AppTab.profile),
            child: FileAvatar(path: avatarPath, fallbackText: name, radius: 24),
          ),
        ],
      ),
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final items = <(String, IconData, PlaceFilter)>[
      (
        'Restaurants',
        Icons.restaurant_rounded,
        const PlaceFilter(category: PlaceCategory.restaurant),
      ),
      (
        'Cafés',
        Icons.local_cafe_rounded,
        const PlaceFilter(category: PlaceCategory.cafe),
      ),
      for (final t in tags) (t, tagIcon(t), PlaceFilter(tag: t)),
    ];

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final (label, icon, filter) = items[i];
          return _CategoryItem(
            label: label,
            icon: icon,
            onTap: () => openSearch(context, initial: filter),
          );
        },
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: scheme.onPrimaryContainer, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentStrip extends StatelessWidget {
  const _RecentStrip({required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: places.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final p = places[i];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => openPlaceDetails(context, p),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: AppImage(
                        path: p.coverImage,
                        icon: categoryIcon(p.category),
                        iconSize: 20,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: text.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          p.rating != null
                              ? RatingBadge(rating: p.rating!)
                              : Text(
                                  p.district,
                                  style: text.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
