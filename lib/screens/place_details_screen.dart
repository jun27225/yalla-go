import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/place.dart';
import '../navigation/routes.dart';
import '../providers/places_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_image.dart';
import '../widgets/common.dart';

/// Google Maps link that drops a pin on the place's exact coordinates, so the
/// right branch opens. Uses the public Maps URL format: no API key needed.
Uri googleMapsUri(Place place) => Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${place.lat},${place.lng}',
    });

/// Google Maps directions from the user's current location to the place.
Uri googleDirectionsUri(Place place) => Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${place.lat},${place.lng}',
    });

/// Opens the dialer with the number filled in. It never starts the call itself.
Uri phoneUri(String phone) => Uri(scheme: 'tel', path: phone);

/// Text used by the Share button: name, category, city, address and Maps link.
String shareText(Place place, String cityName) {
  final location = [place.address, place.district, cityName].where((s) => s.isNotEmpty).join(', ');
  return '${place.name} – ${place.category.label} in $cityName\n'
      '$location\n'
      '${googleMapsUri(place)}\n\n'
      'Found on Yalla Go 💜';
}

/// Opens [uri] in another app (Maps, dialer, browser). If no app accepts it,
/// tries the in-app browser, then shows [failMessage].
Future<void> openExternal(BuildContext context, Uri uri, String failMessage) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && (uri.scheme == 'https' || uri.scheme == 'http')) {
      ok = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    }
  } catch (_) {
    ok = false;
  }
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failMessage)));
}

/// Screen 9 – gallery, rating, address, hours, price, description, contact and
/// actions (favorite, share, maps, directions, call, menu, visited).
class PlaceDetailsScreen extends StatelessWidget {
  const PlaceDetailsScreen({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlacesProvider>();
    final place = provider.placeById(placeId);
    if (place == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.storefront_outlined,
          title: 'Place not found',
          message: 'This place is no longer available.',
        ),
      );
    }

    final cityName = provider.cityName(place.cityId);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final visited = context.select<UserProvider, bool>((u) => u.isVisited(place.id));
    final priceRange = place.menuPriceRange;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            leading: const _CircleAction(child: BackButton()),
            actions: [
              _CircleAction(
                child: IconButton(
                  tooltip: 'Share place',
                  icon: const Icon(Icons.ios_share_rounded),
                  onPressed: () => _share(context, place, cityName),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FavoriteButton(placeId: place.id, onImage: true),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(background: _Gallery(place: place)),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CategoryPill(category: place.category),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          place.tags.join(' · '),
                          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(place.name, style: text.headlineSmall),
                  if (place.localName != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(place.localName!,
                          textDirection: TextDirection.rtl,
                          style: text.titleSmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ),
                  if (place.rating != null || place.priceLevel != null) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (place.rating != null) RatingBadge(rating: place.rating!, reviewCount: place.reviewCount),
                        if (place.priceLevel != null) PriceIndicator(level: place.priceLevel, showLabel: true),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  _RatingCard(place: place),
                  const SizedBox(height: 24),
                  Text('About', style: text.titleMedium),
                  const SizedBox(height: 8),
                  Text(place.description, style: text.bodyMedium?.copyWith(height: 1.6)),
                  const SizedBox(height: 24),
                  Card(
                    child: Column(
                      children: [
                        _InfoRow(
                          icon: Icons.location_on_outlined,
                          title: place.address,
                          subtitle: [place.district, cityName].where((s) => s.isNotEmpty).join(' · '),
                          trailing: TextButton.icon(
                            onPressed: () => _openMaps(context, place),
                            icon: const Icon(Icons.map_outlined, size: 18),
                            label: const Text('Map'),
                          ),
                        ),
                        const Divider(indent: 56),
                        _InfoRow(
                          icon: Icons.schedule_rounded,
                          title: 'Opening hours',
                          subtitle: place.openingHours.isEmpty ? 'Not available yet – check with the place' : null,
                          subtitleWidget: place.openingHours.isEmpty
                              ? null
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final h in place.openingHours)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text('${h.days}:  ${h.hours}',
                                            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                                      ),
                                  ],
                                ),
                        ),
                        const Divider(indent: 56),
                        _InfoRow(
                          icon: Icons.payments_outlined,
                          title: place.priceLevel != null
                              ? '${place.priceLabel} · ${place.priceSymbol}'
                              : priceRange != null
                                  ? 'Menu prices EGP ${priceRange.$1} – ${priceRange.$2}'
                                  : 'Prices not verified yet',
                          subtitle: place.avgPrice != null
                              ? 'About EGP ${place.avgPrice} per person'
                              : priceRange != null
                                  ? (place.menuNote ?? 'From the published menu')
                                  : 'No published price list was available',
                        ),
                        if (place.phone != null) ...[
                          const Divider(indent: 56),
                          _InfoRow(
                            icon: Icons.call_outlined,
                            title: place.phone!,
                            subtitle: 'Opens your phone app – nothing is dialled automatically',
                            trailing: TextButton(
                              onPressed: () =>
                                  openExternal(context, phoneUri(place.phone!), 'No phone app available'),
                              child: const Text('Call'),
                            ),
                          ),
                        ],
                        if (place.website != null) ...[
                          const Divider(indent: 56),
                          _InfoRow(
                            icon: Icons.language_rounded,
                            title: 'Website',
                            subtitle: Uri.tryParse(place.website!)?.host ?? place.website!,
                            trailing: TextButton(
                              onPressed: () =>
                                  openExternal(context, Uri.parse(place.website!), 'Could not open the website'),
                              child: const Text('Open'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openMaps(context, place),
                          icon: const Icon(Icons.map_outlined),
                          label: const Text('Google Maps'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => openExternal(
                              context, googleDirectionsUri(place), 'Could not open directions'),
                          icon: const Icon(Icons.directions_outlined),
                          label: const Text('Directions'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => context.read<UserProvider>().toggleVisited(place.id),
                      style: visited ? OutlinedButton.styleFrom(backgroundColor: scheme.primaryContainer) : null,
                      icon: Icon(visited ? Icons.check_circle_rounded : Icons.add_task_rounded),
                      label: Text(visited ? 'Visited' : 'Mark visited'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SourcesCard(place: place),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place.menu.isEmpty ? 'Menu' : '${place.menu.length} items',
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  Text(
                    priceRange != null ? 'EGP ${priceRange.$1} – ${priceRange.$2}' : 'Not added yet',
                    style: text.titleSmall,
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => openMenu(context, place),
                  icon: const Icon(Icons.menu_book_rounded),
                  label: const Text('View Menu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _openMaps(BuildContext context, Place place) =>
      openExternal(context, googleMapsUri(place), 'Could not open Google Maps');

  static Future<void> _share(BuildContext context, Place place, String cityName) {
    final box = context.findRenderObject() as RenderBox?;
    return SharePlus.instance.share(
      ShareParams(
        subject: place.name,
        text: shareText(place, cityName),
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}

/// Round cream button used over the photo. It has its own border and shadow so
/// it stays visible after the header collapses onto a cream app bar.
class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.warmCream.withValues(alpha: 0.95),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.dustyRose),
          boxShadow: [
            BoxShadow(color: AppColors.deepPlum.withValues(alpha: 0.18), blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: IconTheme(
          data: const IconThemeData(color: AppColors.deepPlum),
          child: child,
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.place});

  final Place place;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.place.images.isEmpty ? [''] : widget.place.images;
    final credit = widget.place.creditFor(images[_index]);
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: images.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => AppImage(
            path: images[i],
            icon: categoryIcon(widget.place.category),
            iconSize: 64,
          ),
        ),
        if (credit != null)
          Positioned(
            left: 12,
            bottom: 12,
            right: images.length > 1 ? 80 : 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (credit.representative)
                  const Padding(padding: EdgeInsets.only(bottom: 4), child: IllustrativeChip()),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.deepPlum.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'Photo: ${credit.author} · ${credit.license}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.warmCream, fontSize: 11),
                  ),
                ),
              ],
            ),
          )
        else if (widget.place.images.isEmpty)
          Positioned(
            left: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.deepPlum.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: const Text('No licensed photo yet',
                  style: TextStyle(color: AppColors.warmCream, fontSize: 11)),
            ),
          ),
        if (images.length > 1)
          Positioned(
            bottom: 12,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.deepPlum.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                '${_index + 1} / ${images.length}',
                style: const TextStyle(color: AppColors.warmCream, fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}

/// Verified rating with its source and date, or an honest "no rating" note.
class _RatingCard extends StatelessWidget {
  const _RatingCard({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final rating = place.rating;

    if (rating == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.star_outline_rounded, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No verified rating yet',
                      style: text.titleSmall?.copyWith(color: scheme.onSecondaryContainer)),
                  const SizedBox(height: 4),
                  Text(
                    'Yalla Go only shows ratings that were checked by hand, with their source and date. '
                    'This place has not been rated yet.',
                    style: text.bodySmall?.copyWith(height: 1.5, color: scheme.onSecondaryContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final full = rating.floor();
    final half = rating - full >= 0.5;
    final sourceLine = [
      if (place.ratingSource != null) 'Rating from ${place.ratingSource}',
      if (place.ratingCheckedOn != null) 'checked ${formatIsoDate(place.ratingCheckedOn)}',
    ].join(', ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Text(rating.toStringAsFixed(1),
                  style: text.headlineMedium?.copyWith(color: scheme.onSecondaryContainer)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  final icon = i < full
                      ? Icons.star_rounded
                      : (i == full && half ? Icons.star_half_rounded : Icons.star_outline_rounded);
                  return Icon(icon, size: 14, color: AppColors.star);
                }),
              ),
              if (place.reviewCount != null) ...[
                const SizedBox(height: 2),
                Text('${place.reviewCount} reviews',
                    style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Verified rating', style: text.titleSmall?.copyWith(color: scheme.onSecondaryContainer)),
                const SizedBox(height: 4),
                Text(
                  [
                    if (sourceLine.isNotEmpty) '$sourceLine. Not a live rating.',
                    if (place.reviewSummary.isNotEmpty) place.reviewSummary,
                  ].join('\n'),
                  style: text.bodySmall?.copyWith(height: 1.5, color: scheme.onSecondaryContainer),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Where each piece of information came from, and when it was last checked.
class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final style = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.5);
    final source = place.source;
    final lines = <String>[
      if (source != null)
        'Location, hours & contact: ${source.name} (${source.license})${source.ref != null ? ' · ${source.ref}' : ''}',
      if (place.menuSource != null)
        'Menu: ${place.menuSource}${place.menuCheckedOn != null ? ', copied ${formatIsoDate(place.menuCheckedOn)}' : ''}',
      // One line per author + licence, e.g. "Photos (3): Marsupium, CC BY-SA 4.0".
      for (final e in _groupCredits(place.photoCredits).entries)
        '${e.key.$1 ? 'Illustrative photo' : e.value > 1 ? 'Photos (${e.value})' : 'Photo'}: '
            '${e.key.$2}, ${e.key.$3} (Wikimedia Commons)',
      if (place.lastVerified != null) 'Last checked: ${formatIsoDate(place.lastVerified)}',
      'Details can change – confirm with the place before visiting.',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_outlined, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Text('Sources', style: text.titleSmall),
            ],
          ),
          const SizedBox(height: 8),
          for (final l in lines) Padding(padding: const EdgeInsets.only(top: 2), child: Text(l, style: style)),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                ?subtitleWidget,
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Counts photos per (illustrative?, author, licence), keeping their order.
Map<(bool, String, String), int> _groupCredits(List<PhotoCredit> credits) {
  final groups = <(bool, String, String), int>{};
  for (final c in credits) {
    final key = (c.representative, c.author, c.license);
    groups[key] = (groups[key] ?? 0) + 1;
  }
  return groups;
}
