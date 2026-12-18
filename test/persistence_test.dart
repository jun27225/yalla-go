import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yalla_go/data/local_storage.dart';
import 'package:yalla_go/models/place.dart';
import 'package:yalla_go/providers/user_provider.dart';
import 'package:yalla_go/screens/place_details_screen.dart';

void main() {
  test(
    'favorites, recent, visited, profile, theme and onboarding survive a restart',
    () async {
      SharedPreferences.setMockInitialValues({});
      final dir = await Directory.systemTemp.createTemp('yalla_go_persist');

      // ---- first app session ----
      var user = UserProvider(await LocalStorage.init(hivePath: dir.path));
      expect(user.onboardingDone, isFalse);
      expect(user.themeMode, ThemeMode.light);

      await user.toggleFavorite('p04');
      await user.toggleFavorite('p02');
      await user.toggleFavorite('p02'); // removed again
      await user.addRecent('p01');
      await user.addRecent('p07');
      await user.addRecent('p01'); // moves to front, no duplicate
      await user.toggleVisited('p11');
      await user.setName('Jana');
      await user.setAvatarPath('/data/avatar.jpg');
      await user.setThemeMode(ThemeMode.dark);
      await user.completeOnboarding();

      // ---- "restart": close Hive and reopen everything from disk ----
      await Hive.close();
      user = UserProvider(await LocalStorage.init(hivePath: dir.path));

      expect(user.favoriteIds, ['p04']);
      expect(user.recentIds, ['p01', 'p07']);
      expect(user.visitedIds, ['p11']);
      expect(user.name, 'Jana');
      expect(user.avatarPath, '/data/avatar.jpg');
      expect(user.themeMode, ThemeMode.dark);
      expect(user.onboardingDone, isTrue);

      // Clearing also persists.
      await user.clearRecent();
      await Hive.close();
      user = UserProvider(await LocalStorage.init(hivePath: dir.path));
      expect(user.recentIds, isEmpty);
      await Hive.close();
    },
  );

  test('recently viewed keeps the 10 newest places', () async {
    SharedPreferences.setMockInitialValues({});
    final dir = await Directory.systemTemp.createTemp('yalla_go_recent');
    final user = UserProvider(await LocalStorage.init(hivePath: dir.path));
    for (var i = 1; i <= 12; i++) {
      await user.addRecent('p$i');
    }
    expect(user.recentIds.length, 10);
    expect(user.recentIds.first, 'p12');
    expect(user.recentIds.last, 'p3');
    await Hive.close();
  });

  test('every place has a valid Google Maps link inside Egypt', () {
    final places =
        (jsonDecode(File('assets/data/places.json').readAsStringSync()) as List)
            .map((e) => Place.fromJson(e as Map<String, dynamic>));
    for (final p in places) {
      final uri = googleMapsUri(p);
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/search/');
      expect(uri.queryParameters['api'], '1');
      expect(uri.queryParameters['query'], '${p.lat},${p.lng}');
      // Egypt bounding box (roughly 22–32°N, 25–37°E).
      expect(p.lat, inInclusiveRange(22.0, 32.0), reason: p.id);
      expect(p.lng, inInclusiveRange(24.5, 37.0), reason: p.id);
    }
  });
}
