// Pure-Dart checks for assets/data/*.json (no Flutter imports), shared by
// `dart run tool/validate_data.dart` and the automated tests.
import 'dart:math' as math;

/// Result of validating the local data files.
class ValidationReport {
  final List<String> errors = [];
  final List<String> warnings = [];

  bool get ok => errors.isEmpty;

  @override
  String toString() => [
        ...errors.map((e) => 'ERROR   $e'),
        ...warnings.map((w) => 'WARNING $w'),
      ].join('\n');
}

const _requiredPlaceFields = ['id', 'name', 'cityId', 'category', 'address', 'lat', 'lng', 'description'];
const _isoDate = r'^\d{4}-\d{2}-\d{2}$';

/// How far (km) a place may be from its city's centre before it is flagged.
const maxDistanceFromCityKm = 35.0;

/// Validates decoded cities.json / places.json. [assetExists] says whether an
/// asset path (e.g. "assets/images/cities/cairo.jpg") is present in the project.
ValidationReport validateData({
  required List<dynamic> cities,
  required List<dynamic> places,
  required bool Function(String path) assetExists,
}) {
  final r = ValidationReport();
  final cityById = <String, Map<String, dynamic>>{};

  for (final (i, raw) in cities.indexed) {
    if (raw is! Map<String, dynamic>) {
      r.errors.add('cities[$i] is not an object');
      continue;
    }
    final id = raw['id'];
    if (id is! String || id.isEmpty) {
      r.errors.add('cities[$i] has no id');
      continue;
    }
    if (cityById.containsKey(id)) r.errors.add('Duplicate city id "$id"');
    cityById[id] = raw;
    if (raw['name'] is! String) r.errors.add('City "$id" has no name');
    final image = raw['image'];
    if (image is String && image.isNotEmpty) {
      if (!assetExists(image)) r.errors.add('City "$id": image file not found: $image');
      if (raw['imageCredit'] == null) r.errors.add('City "$id": image has no imageCredit');
    }
  }

  final placeIds = <String>{};
  final menuIds = <String>{};
  for (final (i, raw) in places.indexed) {
    if (raw is! Map<String, dynamic>) {
      r.errors.add('places[$i] is not an object');
      continue;
    }
    final id = raw['id'] is String ? raw['id'] as String : 'places[$i]';
    String where(String msg) => 'Place "$id": $msg';

    for (final f in _requiredPlaceFields) {
      final v = raw[f];
      if (v == null || (v is String && v.trim().isEmpty)) r.errors.add(where('missing required field "$f"'));
    }
    if (!placeIds.add(id)) r.errors.add('Duplicate place id "$id"');
    if (!RegExp(r'^[a-z0-9-]+$').hasMatch(id)) r.errors.add(where('id must use only a-z, 0-9 and "-"'));

    final category = raw['category'];
    if (category != 'restaurant' && category != 'cafe') {
      r.errors.add(where('category must be "restaurant" or "cafe" (got "$category")'));
    }

    final city = cityById[raw['cityId']];
    if (city == null) r.errors.add(where('cityId "${raw['cityId']}" is not in cities.json'));

    final lat = raw['lat'], lng = raw['lng'];
    if (lat is num && lng is num) {
      // Egypt's bounding box.
      if (lat < 22 || lat > 31.7 || lng < 24.7 || lng > 36.9) {
        r.errors.add(where('coordinates $lat,$lng are outside Egypt'));
      } else if (city != null && city['lat'] is num && city['lng'] is num) {
        final d = distanceKm(lat.toDouble(), lng.toDouble(), (city['lat'] as num).toDouble(),
            (city['lng'] as num).toDouble());
        if (d > maxDistanceFromCityKm) {
          r.errors.add(where('is ${d.toStringAsFixed(0)} km from ${city['name']} – wrong city or coordinates?'));
        }
      }
    } else {
      r.errors.add(where('lat/lng must be numbers'));
    }

    final images = (raw['images'] as List?)?.cast<dynamic>() ?? const [];
    final credits = ((raw['photoCredits'] as List?) ?? const []).whereType<Map>().toList();
    for (final img in images) {
      if (img is! String || !assetExists(img)) r.errors.add(where('image file not found: $img'));
      if (!credits.any((c) => c['path'] == img)) r.errors.add(where('image has no photoCredits entry: $img'));
    }
    for (final c in credits) {
      for (final f in ['author', 'license', 'sourceUrl']) {
        if ((c[f] as String? ?? '').isEmpty) r.errors.add(where('photo credit for ${c['path']} is missing "$f"'));
      }
    }

    final rating = raw['rating'];
    if (rating != null) {
      if (rating is! num || rating < 0 || rating > 5) r.errors.add(where('rating must be between 0 and 5'));
      if (raw['ratingSource'] == null || raw['ratingCheckedOn'] == null) {
        r.errors.add(where('a rating needs "ratingSource" and "ratingCheckedOn"'));
      }
    }
    final priceLevel = raw['priceLevel'];
    if (priceLevel != null && (priceLevel is! int || priceLevel < 1 || priceLevel > 4)) {
      r.errors.add(where('priceLevel must be 1–4 or null'));
    }
    final phone = raw['phone'];
    if (phone != null && !RegExp(r'^(\+20\d{8,10}|1\d{4})$').hasMatch(phone as String)) {
      r.errors.add(where('phone "$phone" should look like +201001234567 (or a 5-digit hotline)'));
    }
    for (final f in ['website', 'menuUrl']) {
      final url = raw[f];
      if (url != null && !(url as String).startsWith(RegExp('https?://'))) {
        r.errors.add(where('$f must start with http:// or https://'));
      }
    }
    for (final f in ['lastVerified', 'ratingCheckedOn', 'menuCheckedOn']) {
      final d = raw[f];
      if (d != null && !RegExp(_isoDate).hasMatch(d as String)) r.errors.add(where('$f must be yyyy-mm-dd'));
    }
    if (raw['lastVerified'] == null) r.warnings.add(where('no lastVerified date'));
    if (raw['source'] == null) r.warnings.add(where('no data source recorded'));

    for (final m in ((raw['menu'] as List?) ?? const []).whereType<Map>()) {
      final mid = m['id'];
      if (mid is! String || !menuIds.add(mid)) r.errors.add(where('duplicate or missing menu item id "$mid"'));
      final price = m['price'];
      if (price is! num || price <= 0) r.errors.add(where('menu item "${m['name']}" needs a positive price'));
      final image = m['image'];
      if (image is String && image.isNotEmpty && !assetExists(image)) {
        r.errors.add(where('menu image not found: $image'));
      }
    }
    if (((raw['menu'] as List?) ?? const []).isNotEmpty && raw['menuSource'] == null) {
      r.errors.add(where('has menu items but no "menuSource"'));
    }
  }
  return r;
}

/// Great-circle distance in kilometres.
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthKm = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * earthKm * math.asin(math.sqrt(a));
}
