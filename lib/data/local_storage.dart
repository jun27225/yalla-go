import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-local persistence.
///
/// * SharedPreferences – small settings (onboarding flag, profile name/photo, theme).
/// * Hive – user lists (favorites, visited, recently viewed).
class LocalStorage {
  LocalStorage._(this._prefs, this._box);

  static const _boxName = 'yalla_go_user';
  static const _kOnboardingDone = 'onboarding_done';
  static const _kUserName = 'user_name';
  static const _kAvatarPath = 'avatar_path';
  static const _kThemeMode = 'theme_mode';
  static const _kFavorites = 'favorites';
  static const _kVisited = 'visited';
  static const _kRecent = 'recent';

  final SharedPreferences _prefs;
  final Box<dynamic> _box;

  /// [hivePath] overrides the storage folder (used by tests).
  static Future<LocalStorage> init({String? hivePath}) async {
    if (hivePath != null) {
      Hive.init(hivePath);
    } else {
      await Hive.initFlutter();
    }
    final box = await Hive.openBox<dynamic>(_boxName);
    final prefs = await SharedPreferences.getInstance();
    return LocalStorage._(prefs, box);
  }

  // ---- Preferences ----
  bool get onboardingDone => _prefs.getBool(_kOnboardingDone) ?? false;
  Future<void> setOnboardingDone(bool value) => _prefs.setBool(_kOnboardingDone, value);

  String get userName => _prefs.getString(_kUserName) ?? '';
  Future<void> setUserName(String value) => _prefs.setString(_kUserName, value);

  String? get avatarPath => _prefs.getString(_kAvatarPath);
  Future<void> setAvatarPath(String? value) =>
      value == null ? _prefs.remove(_kAvatarPath) : _prefs.setString(_kAvatarPath, value);

  ThemeMode get themeMode => ThemeMode.values.firstWhere(
        (m) => m.name == _prefs.getString(_kThemeMode),
        orElse: () => ThemeMode.light,
      );
  Future<void> setThemeMode(ThemeMode mode) => _prefs.setString(_kThemeMode, mode.name);

  // ---- Lists (Hive) ----
  List<String> _list(String key) => List<String>.from(_box.get(key, defaultValue: const <String>[]) as List);

  List<String> get favorites => _list(_kFavorites);
  Future<void> setFavorites(List<String> ids) => _box.put(_kFavorites, ids);

  List<String> get visited => _list(_kVisited);
  Future<void> setVisited(List<String> ids) => _box.put(_kVisited, ids);

  List<String> get recent => _list(_kRecent);
  Future<void> setRecent(List<String> ids) => _box.put(_kRecent, ids);
}
