import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../navigation/routes.dart';
import '../providers/places_provider.dart';
import '../theme/app_theme.dart';
import 'app_image.dart';
import 'common.dart';

/// Full-width card with a large photo, used in Explore & Search results.
class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final city = context.select<PlacesProvider, String>((p) => p.cityName(place.cityId));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPlaceDetails(context, place),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 170,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(path: place.coverImage, icon: categoryIcon(place.category), iconSize: 48),
                  if (place.rating != null)
                    Positioned(left: 12, top: 12, child: RatingBadge(rating: place.rating!, onImage: true)),
                  if (_isIllustrative(place)) const Positioned(left: 12, bottom: 10, child: IllustrativeChip()),
                  Positioned(right: 8, top: 8, child: FavoriteButton(placeId: place.id, onImage: true)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(place.name,
                            style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      PriceIndicator(level: place.priceLevel),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [city, place.district, ...place.tags].where((s) => s.isNotEmpty).join(' · '),
                          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CategoryPill(category: place.category),
                    ],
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

/// Compact portrait card for horizontal carousels on Home.
class PlaceCarouselCard extends StatelessWidget {
  const PlaceCarouselCard({super.key, required this.place, this.width = 210});

  final Place place;
  final double width;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final city = context.select<PlacesProvider, String>((p) => p.cityName(place.cityId));

    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openPlaceDetails(context, place),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(path: place.coverImage, icon: categoryIcon(place.category)),
                    Positioned(right: 6, top: 6, child: FavoriteButton(placeId: place.id, onImage: true, size: 20)),
                    if (place.rating != null)
                      Positioned(left: 10, bottom: 10, child: RatingBadge(rating: place.rating!, onImage: true))
                    else if (_isIllustrative(place))
                      const Positioned(left: 10, bottom: 10, child: IllustrativeChip()),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$city · ${place.category.label}',
                            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        PriceIndicator(level: place.priceLevel),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row-style card with a square thumbnail. Used for top-rated, favorites, visited.
class PlaceListTile extends StatelessWidget {
  const PlaceListTile({super.key, required this.place, this.trailing, this.rank});

  final Place place;
  final Widget? trailing;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final city = context.select<PlacesProvider, String>((p) => p.cityName(place.cityId));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPlaceDetails(context, place),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppImage(
                      path: place.coverImage,
                      icon: categoryIcon(place.category),
                      iconSize: 28,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    if (rank != null)
                      Positioned(
                        left: 6,
                        top: 6,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: scheme.primary,
                          child: Text('$rank',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w800, color: scheme.onPrimary)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      '$city · ${place.category.label}',
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    if (place.rating != null || place.priceLevel != null)
                      Row(
                        children: [
                          if (place.rating != null) ...[
                            RatingBadge(rating: place.rating!),
                            const SizedBox(width: 12),
                          ],
                          PriceIndicator(level: place.priceLevel),
                        ],
                      )
                    else
                      Text(
                        place.district.isEmpty ? place.tags.join(' · ') : place.district,
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              trailing ?? FavoriteButton(placeId: place.id),
            ],
          ),
        ),
      ),
    );
  }
}

/// Whether the place's cover photo is an illustrative (not-this-place) image.
bool _isIllustrative(Place place) => place.creditFor(place.coverImage)?.representative ?? false;
