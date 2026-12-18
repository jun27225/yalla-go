import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yalla_go/data/local_storage.dart';
import 'package:yalla_go/data/places_repository.dart';
import 'package:yalla_go/main.dart';
import 'package:yalla_go/providers/navigation_provider.dart';
import 'package:yalla_go/providers/places_provider.dart';
import 'package:yalla_go/providers/user_provider.dart';
import 'package:yalla_go/screens/main_shell.dart';

void main() {
  late LocalStorage storage;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'onboarding_done': true});
    final dir = await Directory.systemTemp.createTemp('yalla_go_profile');
    storage = await LocalStorage.init(hivePath: dir.path);
  });

  Future<void> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final places = PlacesProvider(PlacesRepository());
    await tester.runAsync(places.load);
    final nav = NavigationProvider()..goTo(AppTab.profile);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: places),
          ChangeNotifierProvider(create: (_) => UserProvider(storage)),
          ChangeNotifierProvider.value(value: nav),
        ],
        child: Builder(
          builder: (context) =>
              MaterialApp(theme: ThemeData.light(), home: const MainShell()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('editing the name via keyboard "done" and via Save works', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.byTooltip('Edit name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tester');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Tester'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Second');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('switching theme from Profile rebuilds the whole app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    final places = PlacesProvider(PlacesRepository());
    await tester.runAsync(places.load);
    final user = UserProvider(storage);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: places),
          ChangeNotifierProvider.value(value: user),
          ChangeNotifierProvider(
            create: (_) => NavigationProvider()..goTo(AppTab.profile),
          ),
        ],
        child: const YallaGoApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(user.themeMode, ThemeMode.dark);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(user.themeMode, ThemeMode.light);
  });
}
