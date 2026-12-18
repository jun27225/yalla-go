import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../providers/navigation_provider.dart';
import '../providers/places_provider.dart';
import '../theme/app_theme.dart';
import 'app_image.dart';

IconData cityIcon(String cityId) => switch (cityId) {
      'cairo' => Icons.location_city_rounded,
      'alexandria' => Icons.sailing_rounded,
      'giza' => Icons.change_history_rounded,
      'mansoura' => Icons.park_rounded,
      'hurghada' => Icons.scuba_diving_rounded,
      'sharm' => Icons.beach_access_rounded,
      _ => Icons.place_rounded,
    };

/// Selects [city] on the Explore tab and switches to it, closing any pushed routes.
void exploreCity(BuildContext context, City city) {
  context.read<PlacesProvider>().selectCity(city.id);
  context.read<NavigationProvider>().goTo(AppTab.explore);
  Navigator.of(context).popUntil((r) => r.isFirst);
}

/// Photo card with the city name over a soft gradient scrim.
class CityCard extends StatelessWidget {
  const CityCard({super.key, required this.city, this.showDetails = false});

  final City city;
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    final count = context.select<PlacesProvider, int>((p) => p.placeCountInCity(city.id));
    return Semantics(
      button: true,
      label: '${city.name}, $count places',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Material(
          child: InkWell(
            onTap: () => exploreCity(context, city),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImage(path: city.image, icon: cityIcon(city.id), label: city.name),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Color(0xCC3A3142)],
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        city.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.warmCream,
                          fontWeight: FontWeight.w800,
                          fontSize: showDetails ? 18 : 15,
                        ),
                      ),
                      if (showDetails) ...[
                        const SizedBox(height: 2),
                        Text(
                          city.tagline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.warmCream.withValues(alpha: 0.85), fontSize: 12),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        '$count places',
                        style: TextStyle(color: AppColors.warmCream.withValues(alpha: 0.85), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
