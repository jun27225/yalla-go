import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 12),
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.rating, this.reviewCount, this.onImage = false});

  final double rating;
  final int? reviewCount;
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: AppColors.star),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: onImage ? AppColors.deepPlum : scheme.onSurface,
          ),
        ),
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '(${_compact(reviewCount!)})',
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
          ),
        ],
      ],
    );
    if (!onImage) return content;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.warmCream.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: content,
    );
  }

  static String _compact(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';
}

/// "$$·· Moderate" style price range indicator.
class PriceIndicator extends StatelessWidget {
  const PriceIndicator({super.key, required this.level, this.showLabel = false});

  /// 1–4, or null when the price range has not been verified.
  final int? level;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final level = this.level;
    if (level == null) {
      return showLabel
          ? Text('Price not verified', style: TextStyle(color: scheme.onSurfaceVariant))
          : const SizedBox.shrink();
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '\$' * level,
            style: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: '\$' * (4 - level),
            style: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.4), fontWeight: FontWeight.w700),
          ),
          if (showLabel)
            TextSpan(
              text: '  ${priceLevelLabel(level)}',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

class CategoryPill extends StatelessWidget {
  const CategoryPill({super.key, required this.category});

  final PlaceCategory category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: category == PlaceCategory.cafe ? scheme.secondaryContainer : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(categoryIcon(category), size: 14, color: scheme.onPrimaryContainer),
          const SizedBox(width: 4),
          Text(
            category.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

IconData categoryIcon(PlaceCategory c) =>
    c == PlaceCategory.cafe ? Icons.local_cafe_rounded : Icons.restaurant_rounded;

IconData tagIcon(String tag) => switch (tag) {
      'Egyptian' => Icons.rice_bowl_rounded,
      'Seafood' => Icons.set_meal_rounded,
      'Grill' => Icons.outdoor_grill_rounded,
      'Italian' => Icons.local_pizza_rounded,
      'Desserts' => Icons.icecream_rounded,
      'Coffee' => Icons.coffee_rounded,
      'Breakfast' => Icons.egg_alt_rounded,
      _ => Icons.restaurant_menu_rounded,
    };

/// Heart toggle wired to [UserProvider].
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.placeId, this.onImage = false, this.size = 22});

  final String placeId;
  final bool onImage;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isFav = context.select<UserProvider, bool>((u) => u.isFavorite(placeId));
    final scheme = Theme.of(context).colorScheme;
    final icon = Icon(
      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      size: size,
      color: isFav ? const Color(0xFFD9667F) : (onImage ? AppColors.deepPlum : scheme.onSurface),
    );
    return Semantics(
      button: true,
      label: isFav ? 'Remove from favorites' : 'Add to favorites',
      child: Material(
        color: onImage ? AppColors.warmCream.withValues(alpha: 0.95) : Colors.transparent,
        shape: onImage ? const CircleBorder(side: BorderSide(color: AppColors.dustyRose)) : const CircleBorder(),
        elevation: onImage ? 2 : 0,
        shadowColor: AppColors.deepPlum.withValues(alpha: 0.4),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.read<UserProvider>().toggleFavorite(placeId),
          child: Padding(padding: const EdgeInsets.all(8), child: icon),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [scheme.primaryContainer, scheme.secondaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(icon, size: 48, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 24),
            Text(title, style: text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              message,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Fake search field that opens the Search screen on tap.
class SearchBarButton extends StatelessWidget {
  const SearchBarButton({super.key, required this.onTap, this.hint = 'Search restaurants & cafés'});

  final VoidCallback onTap;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(child: Text(hint, style: TextStyle(color: scheme.onSurfaceVariant))),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.tune_rounded, size: 18, color: scheme.onPrimaryContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small chip shown on photos that illustrate a dish or area but are not
/// photos of the place itself.
class IllustrativeChip extends StatelessWidget {
  const IllustrativeChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.deepPlum.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: const Text(
        'Illustrative photo',
        style: TextStyle(color: AppColors.warmCream, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
