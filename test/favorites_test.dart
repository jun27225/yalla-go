import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yalla_go/data/local_storage.dart';
import 'package:yalla_go/providers/navigation_provider.dart';
import 'package:yalla_go/screens/favorites_screen.dart';

import 'helpers.dart';

void main() {
  late LocalStorage storage;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    final dir = await Directory.systemTemp.createTemp('yalla_go_fav');
    storage = await LocalStorage.init(hivePath: dir.path);
  });

  // Start every test with no favorites. Hive updates its in-memory copy at
  // once; the disk write is not awaited because a write left over from the
  // previous test's fake-time zone may still be queued ahead of it.
  setUp(() {
    storage.setFavorites([]);
  });

  const screen = Scaffold(body: FavoritesScreen());

  testWidgets('empty Favorites shows the empty state and links to Explore', (
    tester,
  ) async {
    setScreen(tester);
    final app = await pumpWithProviders(tester, storage, screen);
    expect(find.text('No favorites yet'), findsOneWidget);
    expect(find.text('Your saved spots will appear here'), findsOneWidget);
    expect(
      find.text(
        'Tap the heart on any restaurant or café to save it for your next outing.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Explore places'));
    await tester.pumpAndSettle();
    expect(app.nav.tab, AppTab.explore);
  });

  testWidgets('swipe to remove, then Undo brings it back', (tester) async {
    setScreen(tester);
    final app = await pumpWithProviders(tester, storage, screen);
    app.user.toggleFavorite('cai-groppi');
    app.user.toggleFavorite('alx-delices');
    await settleIo(tester);
    expect(find.text('2 saved places'), findsOneWidget);

    await tester.drag(find.text('Groppi'), const Offset(-600, 0));
    await settleIo(tester);
    expect(find.text('Groppi'), findsNothing);
    expect(app.user.isFavorite('cai-groppi'), isFalse);
    expect(find.text('1 saved place'), findsOneWidget);
    expect(find.text('Removed Groppi'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settleIo(tester);
    expect(app.user.isFavorite('cai-groppi'), isTrue);
    expect(find.text('Groppi'), findsOneWidget);
    expect(find.text('2 saved places'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'removing the last favorite with the heart shows the empty state',
    (tester) async {
      setScreen(tester);
      final app = await pumpWithProviders(tester, storage, screen);
      app.user.toggleFavorite('hrg-seashell');
      await settleIo(tester);
      expect(find.text('1 saved place'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove from favorites'));
      await settleIo(tester);
      expect(find.text('No favorites yet'), findsOneWidget);
      expect(app.user.favoriteIds, isEmpty);

      // The Undo bar must close by itself (found on the emulator: a SnackBar
      // with an action no longer times out unless persist is false).
      expect(find.text('Removed Seashell Beach Restaurant & Cafe'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Removed Seashell Beach Restaurant & Cafe'), findsNothing);
    },
  );
}
