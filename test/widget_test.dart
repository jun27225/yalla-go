import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yalla_go/data/local_storage.dart';
import 'package:yalla_go/data/places_repository.dart';
import 'package:yalla_go/main.dart';
import 'package:yalla_go/models/place_filter.dart';
import 'package:yalla_go/providers/navigation_provider.dart';
import 'package:yalla_go/providers/places_provider.dart';
import 'package:yalla_go/providers/user_provider.dart';
import 'package:yalla_go/screens/menu_screen.dart';
import 'package:yalla_go/screens/place_details_screen.dart';
import 'package:yalla_go/screens/search_screen.dart';

import 'helpers.dart';

void main() {
  late LocalStorage storage;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final dir = await Directory.systemTemp.createTemp('yalla_go_test');
    storage = await LocalStorage.init(hivePath: dir.path);
  });

  testWidgets('search narrows results and shows the empty state', (
    tester,
  ) async {
    setScreen(tester);
    await pumpWithProviders(
      tester,
      storage,
      const SearchScreen(initialFilter: PlaceFilter(cityId: 'cairo')),
    );
    expect(find.text('10 results'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'groppi');
    await tester.pumpAndSettle();
    expect(find.text('1 result'), findsOneWidget);
    expect(find.text('Groppi'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'nothing like this');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  testWidgets(
    'details: unrated place shows honest placeholders, address without repeated city',
    (tester) async {
      setScreen(tester);
      await pumpWithProviders(
        tester,
        storage,
        const PlaceDetailsScreen(placeId: 'cai-groppi'),
      );

      expect(find.text('Groppi'), findsOneWidget);
      expect(find.text('No verified rating yet'), findsOneWidget);
      expect(find.text('Talaat Harb Square'), findsOneWidget);
      expect(find.text('Downtown · Cairo'), findsOneWidget);
      expect(find.text('Photo: Roland Unger · CC BY-SA 3.0'), findsOneWidget);
      expect(find.text('Prices not verified yet'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Call'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('+20223911871'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Directions'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Google Maps'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Sources'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.textContaining('OpenStreetMap contributors (ODbL 1.0)'),
        findsOneWidget,
      );
      expect(find.textContaining('Last checked:'), findsOneWidget);
      expect(
        find.text('Not added yet'),
        findsOneWidget,
      ); // menu price in the bottom bar
    },
  );

  testWidgets('details: an illustrative photo is labelled as such', (
    tester,
  ) async {
    setScreen(tester);
    await pumpWithProviders(
      tester,
      storage,
      const PlaceDetailsScreen(placeId: 'man-el-baghl'),
    );
    expect(find.text('Illustrative photo'), findsWidgets);
  });

  testWidgets('details: share and favorite buttons keep a visible background', (
    tester,
  ) async {
    setScreen(tester);
    await pumpWithProviders(
      tester,
      storage,
      const PlaceDetailsScreen(placeId: 'cai-groppi'),
    );
    // Collapse the header completely, as after scrolling down.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1500));
    await tester.pumpAndSettle();
    final share = find.byTooltip('Share place');
    expect(share, findsOneWidget);
    final box = tester.widget<DecoratedBox>(
      find.ancestor(of: share, matching: find.byType(DecoratedBox)).first,
    );
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.border, isNotNull);
    expect(decoration.boxShadow, isNotEmpty);
  });

  testWidgets('menu: real menu shows categories, prices and its source note', (
    tester,
  ) async {
    setScreen(tester);
    await pumpWithProviders(
      tester,
      storage,
      const MenuScreen(placeId: 'hrg-seashell'),
    );
    expect(find.text('Breakfast Meals'), findsOneWidget);
    expect(find.text('American Breakfast'), findsOneWidget);
    expect(find.text('EGP 230'), findsWidgets);
    expect(
      find.textContaining('Prices exclude 14% tax and 12% service'),
      findsOneWidget,
    );
    await tester.tap(find.text('Soup'));
    await tester.pumpAndSettle();
    expect(
      find.text('Lentils Suop'),
      findsNothing,
    ); // no published price → not listed
  });

  testWidgets(
    'menu: missing menu shows the official menu link when there is one',
    (tester) async {
      setScreen(tester);
      await pumpWithProviders(
        tester,
        storage,
        const MenuScreen(placeId: 'cai-abou-el-sid'),
      );
      expect(find.text('Menu not added yet'), findsOneWidget);
      expect(find.text('Open official menu'), findsOneWidget);
    },
  );

  testWidgets('menu: no menu and no link → message only', (tester) async {
    setScreen(tester);
    await pumpWithProviders(
      tester,
      storage,
      const MenuScreen(placeId: 'alx-kadoura'),
    );
    expect(find.text('Menu not added yet'), findsOneWidget);
    expect(find.text('Open official menu'), findsNothing);
  });

  group('offline', () {
    final overrides = NoNetworkOverrides();
    setUp(() => HttpOverrides.global = overrides);
    tearDown(() => HttpOverrides.global = null);

    testWidgets(
      'full flow with the network blocked: splash → onboarding → tabs → details → menu',
      (tester) async {
        setScreen(tester, width: 390, height: 844, dpr: 3);
        final places = PlacesProvider(PlacesRepository());
        await tester.runAsync(places.load);
        expect(places.places, isNotEmpty);
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: places),
              ChangeNotifierProvider(create: (_) => UserProvider(storage)),
              ChangeNotifierProvider(create: (_) => NavigationProvider()),
            ],
            child: const YallaGoApp(),
          ),
        );

        // Splash
        expect(find.text('Yalla Go'), findsOneWidget);
        expect(find.text('Find Your Next Favorite Spot.'), findsOneWidget);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Onboarding (3 pages)
        expect(find.text('Discover New Places'), findsOneWidget);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Explore Before You Go'), findsOneWidget);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Save Your Favorites'), findsOneWidget);
        await tester.tap(find.text('Get Started'));
        await tester.pumpAndSettle();

        // Home: no "Top rated" section while no rating is verified.
        expect(find.text('Where to today?'), findsOneWidget);
        expect(find.text('Featured cities'), findsOneWidget);
        expect(find.text('Top rated'), findsNothing);

        // Cities → Alexandria → Explore filtered to it
        await tester.tap(find.text('See all').first);
        await tester.pumpAndSettle();
        expect(find.text('Sharm El Sheikh'), findsOneWidget);
        await tester.tap(find.text('Alexandria'));
        await tester.pumpAndSettle();
        expect(find.text('Restaurants & cafés in Alexandria'), findsOneWidget);
        expect(find.text('10 places · Recommended'), findsOneWidget);

        // Details → favorite → menu
        final card = find.text('Mohamed Ahmed');
        await tester.scrollUntilVisible(
          card,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(find.text('No verified rating yet'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Add to favorites').first);
        await settleIo(tester);
        await tester.tap(find.text('View Menu'));
        await tester.pumpAndSettle();
        expect(find.text('Menu not added yet'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Favorites & Profile tabs
        await tester.tap(find.text('Favorites').last);
        await tester.pumpAndSettle();
        expect(find.text('1 saved place'), findsOneWidget);
        await tester.tap(find.text('Profile').last);
        await tester.pumpAndSettle();
        expect(find.text('Visited places'), findsOneWidget);

        // Dark theme renders too
        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Home').last);
        await tester.pumpAndSettle();
        expect(find.text('Where to today?'), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(
          overrides.attempts,
          0,
          reason: 'the app must not try to use the network',
        );
      },
    );
  });
}
