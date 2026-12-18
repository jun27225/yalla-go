import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yalla_go/data/data_validator.dart';
import 'package:yalla_go/models/place.dart';

import 'helpers.dart';

void main() {
  final places = loadPlaces();
  final cities = loadCities();

  group('bundled dataset', () {
    test(
      'passes the data validator (ids, fields, cities, coordinates, images, credits)',
      () {
        final report = validateData(
          cities: rawCities(),
          places: rawPlaces(),
          assetExists: (path) => File(path).existsSync(),
        );
        expect(report.errors, isEmpty, reason: report.toString());
      },
    );

    test('has the six cities, each with restaurants and cafés', () {
      expect(cities.map((c) => c.id), [
        'cairo',
        'alexandria',
        'giza',
        'mansoura',
        'hurghada',
        'sharm',
      ]);
      for (final c in cities) {
        final inCity = places.where((p) => p.cityId == c.id);
        expect(
          inCity.where((p) => p.category == PlaceCategory.restaurant).length,
          5,
          reason: c.id,
        );
        expect(
          inCity.any((p) => p.category == PlaceCategory.cafe),
          isTrue,
          reason: c.id,
        );
      }
    });

    test('place ids and menu item ids are unique', () {
      expect(places.map((p) => p.id).toSet().length, places.length);
      final menuIds = places.expand((p) => p.menu).map((m) => m.id).toList();
      expect(menuIds.toSet().length, menuIds.length);
    });

    test(
      'no invented ratings or prices: every value present has a source and date',
      () {
        for (final p in places) {
          if (p.rating != null) {
            expect(p.ratingSource, isNotNull, reason: p.id);
            expect(p.ratingCheckedOn, isNotNull, reason: p.id);
          }
          if (p.menu.isNotEmpty) expect(p.menuSource, isNotNull, reason: p.id);
          expect(p.source, isNotNull, reason: '${p.id} has no data source');
          expect(
            p.lastVerified,
            matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')),
            reason: p.id,
          );
        }
      },
    );

    test('every photo is credited and illustrative photos are flagged', () {
      for (final p in places) {
        for (final img in p.images) {
          final credit = p.creditFor(img);
          expect(credit, isNotNull, reason: '${p.id}: $img');
          expect(credit!.license, isNotEmpty);
          expect(
            credit.sourceUrl,
            startsWith('https://commons.wikimedia.org/'),
          );
        }
      }
      expect(
        places.expand((p) => p.photoCredits).where((c) => c.representative),
        isNotEmpty,
      );
      for (final c in cities) {
        expect(c.imageCredit, isNotNull, reason: c.id);
      }
    });
  });

  group('validator catches bad data', () {
    List<String> errorsFor(
      List<Map<String, dynamic>> places, {
      bool Function(String)? exists,
    }) => validateData(
      cities: rawCities(),
      places: places,
      assetExists: exists ?? (_) => true,
    ).errors;

    test('a clean fixture passes', () {
      expect(errorsFor([fixtureJson()]), isEmpty);
    });

    test('duplicate ids', () {
      expect(
        errorsFor([fixtureJson(), fixtureJson()]),
        contains('Duplicate place id "test-place"'),
      );
    });

    test('unknown city', () {
      expect(
        errorsFor([fixtureJson(cityId: 'luxor')]).join(),
        contains('is not in cities.json'),
      );
    });

    test('coordinates outside Egypt or in the wrong city', () {
      expect(
        errorsFor([fixtureJson(lat: 48.85, lng: 2.35)]).join(),
        contains('outside Egypt'),
      );
      // Alexandria coordinates on a place that says it is in Cairo.
      expect(
        errorsFor([fixtureJson(lat: 31.2, lng: 29.9)]).join(),
        contains('wrong city or coordinates'),
      );
    });

    test('missing required fields', () {
      final json = fixtureJson()..remove('address');
      expect(
        errorsFor([json]).join(),
        contains('missing required field "address"'),
      );
    });

    test('missing image file and missing photo credit', () {
      final json = fixtureJson(
        extra: {
          'images': ['assets/images/places/nope.jpg'],
        },
      );
      final errors = errorsFor([json], exists: (_) => false).join('\n');
      expect(errors, contains('image file not found'));
      expect(errors, contains('no photoCredits entry'));
    });

    test('a rating without source and date is rejected', () {
      final errors = errorsFor([
        fixtureJson(extra: {'rating': 4.5}),
      ]).join();
      expect(errors, contains('needs "ratingSource" and "ratingCheckedOn"'));
    });

    test('bad phone, url, date and menu price', () {
      final errors = errorsFor([
        fixtureJson(
          extra: {
            'phone': '0123',
            'website': 'www.example.com',
            'lastVerified': '18/12/2026',
            'menu': [
              {'id': 'm1', 'name': 'Tea', 'price': 0},
            ],
            'menuSource': 'Example',
          },
        ),
      ]).join('\n');
      expect(errors, contains('phone "0123"'));
      expect(errors, contains('website must start with'));
      expect(errors, contains('lastVerified must be yyyy-mm-dd'));
      expect(errors, contains('needs a positive price'));
    });
  });

  group('missing optional data', () {
    test(
      'a place with only the required fields parses with honest defaults',
      () {
        final p = fixture();
        expect(p.rating, isNull);
        expect(p.hasRating, isFalse);
        expect(p.reviewCount, isNull);
        expect(p.priceLevel, isNull);
        expect(p.hasPrice, isFalse);
        expect(p.priceLabel, 'Price not verified');
        expect(p.menuPriceRange, isNull);
        expect(p.menuCategories, isEmpty);
        expect(p.openingHours, isEmpty);
        expect(p.images, isEmpty);
        expect(p.coverImage, '');
        expect(p.phone, isNull);
        expect(p.district, '');
      },
    );

    test('menu price range and categories come from the menu', () {
      final p = fixture(
        extra: {
          'menu': [
            {
              'id': 'a',
              'name': 'Tea',
              'price': 20,
              'category': 'Drinks',
              'type': 'drink',
            },
            {'id': 'b', 'name': 'Ful', 'price': 45.5, 'category': 'Breakfast'},
          ],
        },
      );
      expect(p.menuPriceRange, (20, 45.5));
      expect(p.menuCategories, ['Drinks', 'Breakfast']);
      expect(p.menu.first.isDrink, isTrue);
    });

    test('dates are shown in a readable form', () {
      expect(formatIsoDate('2026-12-18'), '18 Dec 2026');
      expect(formatIsoDate(null), '');
    });
  });

  group('no API keys, cloud services or network data', () {
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();

    test(
      'no Firebase, Google Maps SDK, Places API or HTTP client packages',
      () {
        for (final banned in [
          'firebase',
          'google_maps_flutter',
          'google_place',
          'geolocator',
          'http:',
          'dio:',
        ]) {
          expect(
            pubspec.contains(banned),
            isFalse,
            reason: 'pubspec.yaml mentions $banned',
          );
        }
      },
    );

    test('no API keys anywhere in the app', () {
      for (final text in [sources, manifest]) {
        expect(text.contains('maps.googleapis.com'), isFalse);
        expect(text.contains('com.google.android.geo.API_KEY'), isFalse);
        expect(RegExp(r'AIza[0-9A-Za-z_\-]{20,}').hasMatch(text), isFalse);
        expect(
          RegExp(r'api[_-]?key', caseSensitive: false).hasMatch(text),
          isFalse,
        );
      }
    });

    test('data is read only from bundled assets', () {
      expect(sources.contains('HttpClient'), isFalse);
      expect(sources.contains('Image.network'), isFalse);
      expect(sources.contains('NetworkImage'), isFalse);
    });
  });
}
