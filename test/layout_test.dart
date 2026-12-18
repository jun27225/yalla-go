// Renders every screen on a small phone (320x568, e.g. iPhone SE 1st gen) and
// on a regular phone, in light and dark themes, and fails on any overflow or
// other rendering error.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yalla_go/data/local_storage.dart';
import 'package:yalla_go/providers/navigation_provider.dart';
import 'package:yalla_go/screens/cities_screen.dart';
import 'package:yalla_go/screens/main_shell.dart';
import 'package:yalla_go/screens/menu_screen.dart';
import 'package:yalla_go/screens/onboarding_screen.dart';
import 'package:yalla_go/screens/place_details_screen.dart';
import 'package:yalla_go/screens/search_screen.dart';
import 'package:yalla_go/screens/splash_screen.dart';

import 'helpers.dart';

void main() {
  late LocalStorage storage;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final dir = await Directory.systemTemp.createTemp('yalla_go_layout');
    storage = await LocalStorage.init(hivePath: dir.path);
    await storage.setFavorites(['cai-groppi', 'hrg-seashell', 'ssh-onions']);
    await storage.setRecent(['alx-delices', 'giz-khufus']);
    await storage.setVisited(['cai-el-fishawy']);
  });

  final screens = <String, Widget Function()>{
    'Onboarding': () => const OnboardingScreen(),
    'Cities': () => const CitiesScreen(),
    'Search': () => const SearchScreen(),
    'Details (photos, phone, hours)': () =>
        const PlaceDetailsScreen(placeId: 'cai-groppi'),
    'Details (illustrative photo)': () =>
        const PlaceDetailsScreen(placeId: 'man-el-baghl'),
    'Details (real menu)': () =>
        const PlaceDetailsScreen(placeId: 'hrg-seashell'),
    'Details (no tags, long names)': () =>
        const PlaceDetailsScreen(placeId: 'ssh-onions'),
    'Menu (real)': () => const MenuScreen(placeId: 'hrg-seashell'),
    'Menu (empty, with link)': () =>
        const MenuScreen(placeId: 'cai-abou-el-sid'),
  };

  final sizes = {
    'small 320x568': const Size(320, 568),
    'phone 411x914': const Size(411, 914),
  };

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    for (final size in sizes.entries) {
      group('${theme.name} · ${size.key}', () {
        testWidgets('Splash', (tester) async {
          setScreen(
            tester,
            width: size.value.width,
            height: size.value.height,
            dpr: 2,
          );
          await pumpWithProviders(
            tester,
            storage,
            const SplashScreen(),
            themeMode: theme,
          );
          expect(tester.takeException(), isNull);
          // Let the splash timer finish (it navigates away) so no timer is left pending.
          await tester.pump(const Duration(seconds: 3));
          await tester.pumpAndSettle();
        });

        for (final tab in AppTab.values) {
          testWidgets('tab ${tab.name}', (tester) async {
            setScreen(
              tester,
              width: size.value.width,
              height: size.value.height,
              dpr: 2,
            );
            await pumpWithProviders(
              tester,
              storage,
              const MainShell(),
              themeMode: theme,
              nav: NavigationProvider()..goTo(tab),
            );
            expect(tester.takeException(), isNull);
            // Scroll to the bottom too, so every section gets laid out.
            final scrollables = find.byType(Scrollable);
            if (scrollables.evaluate().isNotEmpty) {
              await tester.drag(scrollables.first, const Offset(0, -3000));
              await tester.pumpAndSettle();
            }
            expect(tester.takeException(), isNull);
          });
        }

        for (final s in screens.entries) {
          testWidgets(s.key, (tester) async {
            setScreen(
              tester,
              width: size.value.width,
              height: size.value.height,
              dpr: 2,
            );
            await pumpWithProviders(
              tester,
              storage,
              s.value(),
              themeMode: theme,
            );
            expect(tester.takeException(), isNull);
            if (find.byType(Scrollable).evaluate().isNotEmpty) {
              await tester.drag(
                find.byType(Scrollable).first,
                const Offset(0, -3000),
              );
              await tester.pumpAndSettle();
            }
            expect(tester.takeException(), isNull);
          });
        }

        testWidgets('Filter sheet', (tester) async {
          setScreen(
            tester,
            width: size.value.width,
            height: size.value.height,
            dpr: 2,
          );
          await pumpWithProviders(
            tester,
            storage,
            const SearchScreen(),
            themeMode: theme,
          );
          await tester.tap(find.byTooltip('Filters'));
          await tester.pumpAndSettle();
          expect(find.byType(DraggableScrollableSheet), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.drag(
            find.byType(Scrollable).last,
            const Offset(0, -2000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      });
    }
  }
}
