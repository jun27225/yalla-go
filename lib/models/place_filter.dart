import 'place.dart';

enum SortOption {
  recommended('Recommended'),
  ratingHighToLow('Rating: high to low'),
  ratingLowToHigh('Rating: low to high'),
  priceLowToHigh('Price: low to high'),
  priceHighToLow('Price: high to low');

  const SortOption(this.label);
  final String label;
}

/// Immutable set of search / filter / sort options applied to a list of places.
class PlaceFilter {
  const PlaceFilter({
    this.query = '',
    this.cityId,
    this.category,
    this.tag,
    this.minRating = 0,
    this.priceLevels = const {},
    this.sort = SortOption.recommended,
  });

  final String query;
  final String? cityId;
  final PlaceCategory? category;
  final String? tag;
  final double minRating;
  final Set<int> priceLevels;
  final SortOption sort;

  /// Number of filters set (query excluded), for badges.
  int get activeCount =>
      (cityId != null ? 1 : 0) +
      (category != null ? 1 : 0) +
      (tag != null ? 1 : 0) +
      (minRating > 0 ? 1 : 0) +
      (priceLevels.isNotEmpty ? 1 : 0) +
      (sort != SortOption.recommended ? 1 : 0);

  PlaceFilter copyWith({
    String? query,
    String? Function()? cityId,
    PlaceCategory? Function()? category,
    String? Function()? tag,
    double? minRating,
    Set<int>? priceLevels,
    SortOption? sort,
  }) =>
      PlaceFilter(
        query: query ?? this.query,
        cityId: cityId != null ? cityId() : this.cityId,
        category: category != null ? category() : this.category,
        tag: tag != null ? tag() : this.tag,
        minRating: minRating ?? this.minRating,
        priceLevels: priceLevels ?? this.priceLevels,
        sort: sort ?? this.sort,
      );

  List<Place> apply(List<Place> places) {
    final q = query.trim().toLowerCase();
    final result = places.where((p) {
      if (q.isNotEmpty &&
          !p.name.toLowerCase().contains(q) &&
          !(p.localName?.toLowerCase().contains(q) ?? false) &&
          !p.district.toLowerCase().contains(q) &&
          !p.tags.any((t) => t.toLowerCase().contains(q))) {
        return false;
      }
      if (cityId != null && p.cityId != cityId) return false;
      if (category != null && p.category != category) return false;
      if (tag != null && !p.tags.contains(tag)) return false;
      // Places without a verified rating / price are hidden only when the user
      // asks for a minimum rating / a price level.
      if (minRating > 0 && (p.rating == null || p.rating! < minRating)) return false;
      if (priceLevels.isNotEmpty && (p.priceLevel == null || !priceLevels.contains(p.priceLevel))) {
        return false;
      }
      return true;
    }).toList();

    switch (sort) {
      case SortOption.recommended:
        result.sort((a, b) {
          if (a.featured != b.featured) return a.featured ? -1 : 1;
          final byRating = _compareNullsLast(b.rating, a.rating, a.rating, b.rating);
          return byRating != 0 ? byRating : a.name.compareTo(b.name);
        });
      case SortOption.ratingHighToLow:
        result.sort((a, b) => _compareNullsLast(b.rating, a.rating, a.rating, b.rating));
      case SortOption.ratingLowToHigh:
        result.sort((a, b) => _compareNullsLast(a.rating, b.rating, a.rating, b.rating));
      case SortOption.priceLowToHigh:
        result.sort((a, b) => _compareNullsLast(_price(a), _price(b), _price(a), _price(b)));
      case SortOption.priceHighToLow:
        result.sort((a, b) => _compareNullsLast(_price(b), _price(a), _price(a), _price(b)));
    }
    return result;
  }

  /// Price used for sorting: average spend if known, otherwise the price level
  /// scaled to a rough EGP figure so both kinds of data sort together.
  static num? _price(Place p) => p.avgPrice ?? (p.priceLevel == null ? null : p.priceLevel! * 250);

  /// Compares [x] to [y]; places whose value is unknown ([a] or [b] null) always
  /// go last, whatever the sort direction.
  static int _compareNullsLast(num? x, num? y, num? a, num? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return x!.compareTo(y!);
  }
}
