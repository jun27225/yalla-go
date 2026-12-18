import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:yalla_go/data/local_storage.dart';
import 'package:yalla_go/data/places_repository.dart';
import 'package:yalla_go/models/city.dart';
import 'package:yalla_go/models/place.dart';
import 'package:yalla_go/providers/navigation_provider.dart';
import 'package:yalla_go/providers/places_provider.dart';
import 'package:yalla_go/providers/user_provider.dart';
import 'package:yalla_go/theme/app_theme.dart';

List<dynamic> rawPlaces() =>
    jsonDecode(File('assets/data/places.json').readAsStringSync()) as List;
List<dynamic> rawCities() =>
    jsonDecode(File('assets/data/cities.json').readAsStringSync()) as List;

List<Place> loadPlaces() =>
    rawPlaces().map((e) => Place.fromJson(e as Map<String, dynamic>)).toList();
List<City> loadCities() =>
    rawCities().map((e) => City.fromJson(e as Map<String, dynamic>)).toList();

/// A made-up place used only by tests (never shipped). Every optional field is
/// left out unless given, so it also checks that missing data is handled.
Map<String, dynamic> fixtureJson({
  String id = 'test-place',
  String name = 'Test Place',
  String cityId = 'cairo',
  String category = 'restaurant',
  double lat = 30.05,
  double lng = 31.24,
  Map<String, dynamic> extra = const {},
}) => {
  'id': id,
  'name': name,
  'cityId': cityId,
  'category': category,
  'address': '1 Example St',
  'description': 'Fixture for tests.',
  'lat': lat,
  'lng': lng,
  ...extra,
};

Place fixture({
  String id = 'test-place',
  String name = 'Test Place',
  String category = 'restaurant',
  Map<String, dynamic> extra = const {},
}) => Place.fromJson(
  fixtureJson(id: id, name: name, category: category, extra: extra),
);

/// Sets a phone-sized logical screen (default: Pixel 6, 411x914).
void setScreen(
  WidgetTester tester, {
  double width = 411,
  double height = 914,
  double dpr = 2.625,
}) {
  tester.view.physicalSize = Size(width * dpr, height * dpr);
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);
}

/// Pumps [home] inside the app's providers, with real data from the assets.
Future<({PlacesProvider places, UserProvider user, NavigationProvider nav})>
pumpWithProviders(
  WidgetTester tester,
  LocalStorage storage,
  Widget home, {
  ThemeMode themeMode = ThemeMode.light,
  NavigationProvider? nav,
}) async {
  final places = PlacesProvider(PlacesRepository());
  await tester.runAsync(places.load);
  final user = UserProvider(storage);
  final navigation = nav ?? NavigationProvider();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: places),
        ChangeNotifierProvider.value(value: user),
        ChangeNotifierProvider.value(value: navigation),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (places: places, user: user, nav: navigation);
}

/// Blocks every network connection: any attempt throws, so a test passing
/// under this proves the code path works offline.
class NoNetworkOverrides extends HttpOverrides {
  int attempts = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    attempts++;
    throw const SocketException('Network access is blocked in this test');
  }
}

/// Lets real asynchronous work (Hive writes, file copies) finish while the
/// widget-test clock is faked. Call it after any action that saves data.
Future<void> settleIo(WidgetTester tester, {int rounds = 8}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}
