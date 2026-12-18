import 'package:flutter_test/flutter_test.dart';
import 'package:yalla_go/models/place.dart';
import 'package:yalla_go/models/place_filter.dart';
import 'package:yalla_go/screens/place_details_screen.dart';

import 'helpers.dart';

void main() {
  final places = loadPlaces();

  group('search', () {
    test('by name, case-insensitive', () {
      expect(
        const PlaceFilter(query: 'GROPPI').apply(places).map((p) => p.id),
        ['cai-groppi'],
      );
    });

    test('by Arabic name', () {
      expect(const PlaceFilter(query: 'جروبي').apply(places).map((p) => p.id), [
        'cai-groppi',
      ]);
    });

    test('by district and by tag', () {
      final zamalek = const PlaceFilter(query: 'zamalek').apply(places);
      expect(zamalek, isNotEmpty);
      expect(zamalek.every((p) => p.district == 'Zamalek'), isTrue);
      final seafood = const PlaceFilter(query: 'seafood').apply(places);
      expect(
        seafood.every(
          (p) => p.tags.any((t) => t.toLowerCase().contains('seafood')),
        ),
        isTrue,
      );
    });

    test('no match gives an empty list', () {
      expect(
        const PlaceFilter(query: 'nothing like this').apply(places),
        isEmpty,
      );
    });
  });

  group('filters', () {
    test('by city and category', () {
      final r = const PlaceFilter(
        cityId: 'giza',
        category: PlaceCategory.cafe,
      ).apply(places);
      expect(r.length, 5);
      expect(
        r.every((p) => p.cityId == 'giza' && p.category == PlaceCategory.cafe),
        isTrue,
      );
    });

    test('by tag', () {
      final r = const PlaceFilter(tag: 'Historic').apply(places);
      expect(r, isNotEmpty);
      expect(r.every((p) => p.tags.contains('Historic')), isTrue);
    });

    final rated = [
      fixture(id: 'a', name: 'A', extra: {'rating': 4.6, 'priceLevel': 2}),
      fixture(id: 'b', name: 'B', extra: {'rating': 3.9, 'priceLevel': 3}),
      fixture(id: 'c', name: 'C'), // no rating, no price
    ];

    test('rating and price filters hide places without verified values', () {
      expect(const PlaceFilter(minRating: 4).apply(rated).map((p) => p.id), [
        'a',
      ]);
      expect(
        const PlaceFilter(priceLevels: {3}).apply(rated).map((p) => p.id),
        ['b'],
      );
    });

    test(
      'without those filters, places with missing data are still listed',
      () {
        expect(const PlaceFilter().apply(rated).length, 3);
      },
    );

    test('activeCount and copyWith', () {
      const f = PlaceFilter(cityId: 'cairo', tag: 'Coffee');
      expect(f.activeCount, 2);
      final cleared = f.copyWith(cityId: () => null);
      expect(cleared.cityId, isNull);
      expect(cleared.tag, 'Coffee');
    });
  });

  group('sorting', () {
    final list = [
      fixture(id: 'none', name: 'No data'),
      fixture(id: 'low', name: 'Low', extra: {'rating': 3.5, 'priceLevel': 1}),
      fixture(
        id: 'high',
        name: 'High',
        extra: {'rating': 4.8, 'avgPrice': 900},
      ),
      fixture(id: 'mid', name: 'Mid', extra: {'rating': 4.1, 'priceLevel': 2}),
    ];
    List<String> ids(SortOption s) =>
        PlaceFilter(sort: s).apply(list).map((p) => p.id).toList();

    test('by rating, unknown ratings always last', () {
      expect(ids(SortOption.ratingHighToLow), ['high', 'mid', 'low', 'none']);
      expect(ids(SortOption.ratingLowToHigh), ['low', 'mid', 'high', 'none']);
    });

    test('by price, unknown prices always last', () {
      expect(ids(SortOption.priceLowToHigh), ['low', 'mid', 'high', 'none']);
      expect(ids(SortOption.priceHighToLow), ['high', 'mid', 'low', 'none']);
    });

    test('recommended puts featured places first', () {
      final r = const PlaceFilter().apply(places);
      final firstNonFeatured = r.indexWhere((p) => !p.featured);
      expect(r.skip(firstNonFeatured).any((p) => p.featured), isFalse);
    });
  });

  group('external links (no API key needed)', () {
    final groppi = places.firstWhere((p) => p.id == 'cai-groppi');

    test('Google Maps link drops a pin on the exact branch coordinates', () {
      final uri = googleMapsUri(groppi);
      expect(
        uri.toString(),
        'https://www.google.com/maps/search/?api=1&query=${groppi.lat}%2C${groppi.lng}',
      );
      expect(uri.queryParameters.containsKey('key'), isFalse);
    });

    test('directions link targets the same coordinates', () {
      final uri = googleDirectionsUri(groppi);
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/dir/');
      expect(uri.queryParameters['destination'], '${groppi.lat},${groppi.lng}');
    });

    test('phone link opens the dialer (tel:) and never calls by itself', () {
      expect(phoneUri('+20223911871').toString(), 'tel:+20223911871');
      expect(phoneUri('19914').toString(), 'tel:19914');
    });

    test('share text has name, city, address and the Maps link', () {
      final text = shareText(groppi, 'Cairo');
      expect(text, contains('Groppi'));
      expect(text, contains('Cairo'));
      expect(text, contains(groppi.address));
      expect(text, contains(groppi.district));
      expect(text, contains(googleMapsUri(groppi).toString()));
      expect(text.toLowerCase(), isNot(contains('rating')));
    });

    test('every place gets a valid Maps link', () {
      for (final p in places) {
        final q = googleMapsUri(
          p,
        ).queryParameters['query']!.split(',').map(double.parse).toList();
        expect(q, [p.lat, p.lng], reason: p.id);
      }
    });
  });
}
