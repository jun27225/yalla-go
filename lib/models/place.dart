enum PlaceCategory {
  restaurant('Restaurant'),
  cafe('Café');

  const PlaceCategory(this.label);
  final String label;

  static PlaceCategory fromString(String value) =>
      value.toLowerCase() == 'cafe' ? PlaceCategory.cafe : PlaceCategory.restaurant;
}

class OpeningHours {
  const OpeningHours({required this.days, required this.hours});

  final String days;
  final String hours;

  factory OpeningHours.fromJson(Map<String, dynamic> json) =>
      OpeningHours(days: json['days'] as String, hours: json['hours'] as String);
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    required this.isDrink,
  });

  final String id;
  final String name;
  final String description;

  /// Price in EGP as published by the place.
  final num price;
  final String category;

  /// Local asset path, or '' when there is no licensed photo of this item.
  final String image;
  final bool isDrink;

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        price: json['price'] as num,
        category: json['category'] as String? ?? 'Menu',
        image: json['image'] as String? ?? '',
        isDrink: json['type'] == 'drink',
      );
}

/// Who took a photo and under which licence. Shown in the app next to the photo.
class PhotoCredit {
  const PhotoCredit({
    required this.path,
    required this.author,
    required this.license,
    required this.sourceUrl,
    this.representative = false,
  });

  final String path;
  final String author;
  final String license;
  final String sourceUrl;

  /// True when the photo illustrates the kind of food/area but is NOT a photo
  /// of this specific place. The app labels such photos "Illustrative photo".
  final bool representative;

  factory PhotoCredit.fromJson(Map<String, dynamic> json) => PhotoCredit(
        path: json['path'] as String,
        author: json['author'] as String? ?? 'Unknown',
        license: json['license'] as String? ?? '',
        sourceUrl: json['sourceUrl'] as String? ?? '',
        representative: json['representative'] as bool? ?? false,
      );
}

/// Where the place's basic facts (location, hours, phone) come from.
class DataSource {
  const DataSource({required this.name, required this.license, this.ref, this.url});

  final String name;
  final String license;
  final String? ref;
  final String? url;

  factory DataSource.fromJson(Map<String, dynamic> json) => DataSource(
        name: json['name'] as String,
        license: json['license'] as String? ?? '',
        ref: json['ref'] as String?,
        url: json['url'] as String?,
      );
}

/// A real restaurant or café. Every optional field is null (or empty) when it
/// has not been verified yet: the UI then says so instead of inventing a value.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.cityId,
    required this.category,
    required this.tags,
    required this.featured,
    required this.description,
    required this.images,
    required this.address,
    required this.lat,
    required this.lng,
    required this.openingHours,
    required this.menu,
    this.localName,
    this.district = '',
    this.photoCredits = const [],
    this.rating,
    this.reviewCount,
    this.ratingSource,
    this.ratingCheckedOn,
    this.reviewSummary = '',
    this.openingHoursRaw,
    this.priceLevel,
    this.avgPrice,
    this.phone,
    this.website,
    this.menuUrl,
    this.menuSource,
    this.menuCheckedOn,
    this.menuNote,
    this.source,
    this.lastVerified,
  });

  final String id;
  final String name;

  /// Name as written locally (usually Arabic), when it differs from [name].
  final String? localName;
  final String cityId;
  final String district;
  final PlaceCategory category;
  final List<String> tags;
  final bool featured;
  final String description;
  final List<String> images;
  final List<PhotoCredit> photoCredits;

  /// Manually checked rating (0–5), or null when none has been verified.
  final double? rating;
  final int? reviewCount;

  /// e.g. "Google Maps", "Tripadvisor".
  final String? ratingSource;

  /// ISO date (yyyy-mm-dd) the rating was checked.
  final String? ratingCheckedOn;
  final String reviewSummary;

  /// Street address without the district or city (they are shown separately).
  final String address;
  final double lat;
  final double lng;
  final List<OpeningHours> openingHours;

  /// Original OpenStreetMap opening_hours value.
  final String? openingHoursRaw;

  /// 1 (budget) to 4 (luxury), or null when unknown.
  final int? priceLevel;

  /// Approximate spend per person in EGP, or null when unknown.
  final int? avgPrice;
  final String? phone;
  final String? website;

  /// Link to the place's own menu page, if it publishes one.
  final String? menuUrl;
  final List<MenuItem> menu;
  final String? menuSource;
  final String? menuCheckedOn;
  final String? menuNote;
  final DataSource? source;

  /// ISO date (yyyy-mm-dd) the record was last checked.
  final String? lastVerified;

  bool get hasRating => rating != null;
  bool get hasPrice => priceLevel != null;

  String get priceSymbol => '\$' * (priceLevel ?? 0);

  String get priceLabel => priceLevel == null ? 'Price not verified' : priceLevelLabel(priceLevel!);

  String get coverImage => images.isNotEmpty ? images.first : '';

  PhotoCredit? creditFor(String path) {
    for (final c in photoCredits) {
      if (c.path == path) return c;
    }
    return null;
  }

  /// Lowest and highest menu price, or null when there is no menu.
  (num, num)? get menuPriceRange {
    if (menu.isEmpty) return null;
    var min = menu.first.price, max = menu.first.price;
    for (final m in menu) {
      if (m.price < min) min = m.price;
      if (m.price > max) max = m.price;
    }
    return (min, max);
  }

  /// Menu categories in the order they first appear.
  List<String> get menuCategories {
    final seen = <String>[];
    for (final item in menu) {
      if (!seen.contains(item.category)) seen.add(item.category);
    }
    return seen;
  }

  factory Place.fromJson(Map<String, dynamic> json) => Place(
        id: json['id'] as String,
        name: json['name'] as String,
        localName: json['localName'] as String?,
        cityId: json['cityId'] as String,
        district: json['district'] as String? ?? '',
        category: PlaceCategory.fromString(json['category'] as String),
        tags: List<String>.from(json['tags'] as List? ?? const []),
        featured: json['featured'] as bool? ?? false,
        description: json['description'] as String? ?? '',
        images: List<String>.from(json['images'] as List? ?? const []),
        photoCredits: (json['photoCredits'] as List? ?? const [])
            .map((e) => PhotoCredit.fromJson(e as Map<String, dynamic>))
            .toList(),
        rating: (json['rating'] as num?)?.toDouble(),
        reviewCount: (json['reviewCount'] as num?)?.toInt(),
        ratingSource: json['ratingSource'] as String?,
        ratingCheckedOn: json['ratingCheckedOn'] as String?,
        reviewSummary: json['reviewSummary'] as String? ?? '',
        address: json['address'] as String? ?? '',
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        openingHours: (json['openingHours'] as List? ?? const [])
            .map((e) => OpeningHours.fromJson(e as Map<String, dynamic>))
            .toList(),
        openingHoursRaw: json['openingHoursRaw'] as String?,
        priceLevel: (json['priceLevel'] as num?)?.toInt(),
        avgPrice: (json['avgPrice'] as num?)?.toInt(),
        phone: json['phone'] as String?,
        website: json['website'] as String?,
        menuUrl: json['menuUrl'] as String?,
        menu: (json['menu'] as List? ?? const [])
            .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        menuSource: json['menuSource'] as String?,
        menuCheckedOn: json['menuCheckedOn'] as String?,
        menuNote: json['menuNote'] as String?,
        source: json['source'] == null ? null : DataSource.fromJson(json['source'] as Map<String, dynamic>),
        lastVerified: json['lastVerified'] as String?,
      );
}

String priceLevelLabel(int level) => switch (level) {
      1 => 'Budget',
      2 => 'Moderate',
      3 => 'Pricey',
      _ => 'Luxury',
    };

/// "2026-12-18" → "18 Dec 2026". Returns the input unchanged if it isn't ISO.
String formatIsoDate(String? iso) {
  if (iso == null) return '';
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
