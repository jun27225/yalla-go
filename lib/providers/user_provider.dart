import 'package:flutter/material.dart';

import '../data/local_storage.dart';

/// Everything about the (local, login-free) user: profile, favorites,
/// visited & recently viewed places, theme and onboarding status.
class UserProvider extends ChangeNotifier {
  UserProvider(this._storage)
      : _favorites = _storage.favorites,
        _visited = _storage.visited,
        _recent = _storage.recent,
        _name = _storage.userName,
        _avatarPath = _storage.avatarPath,
        _themeMode = _storage.themeMode,
        _onboardingDone = _storage.onboardingDone;

  static const _maxRecent = 10;

  final LocalStorage _storage;

  List<String> _favorites;
  List<String> _visited;
  List<String> _recent;
  String _name;
  String? _avatarPath;
  ThemeMode _themeMode;
  bool _onboardingDone;

  List<String> get favoriteIds => List.unmodifiable(_favorites);
  List<String> get visitedIds => List.unmodifiable(_visited);
  List<String> get recentIds => List.unmodifiable(_recent);
  String get name => _name;
  String get displayName => _name.trim().isEmpty ? 'Explorer' : _name.trim();
  String? get avatarPath => _avatarPath;
  ThemeMode get themeMode => _themeMode;
  bool get onboardingDone => _onboardingDone;

  bool isFavorite(String id) => _favorites.contains(id);
  bool isVisited(String id) => _visited.contains(id);

  Future<void> toggleFavorite(String id) async {
    _favorites = isFavorite(id) ? (_favorites..remove(id)) : [id, ..._favorites];
    notifyListeners();
    await _storage.setFavorites(_favorites);
  }

  Future<void> removeFavorite(String id) async {
    if (!isFavorite(id)) return;
    await toggleFavorite(id);
  }

  Future<void> toggleVisited(String id) async {
    _visited = isVisited(id) ? (_visited..remove(id)) : [id, ..._visited];
    notifyListeners();
    await _storage.setVisited(_visited);
  }

  Future<void> addRecent(String id) async {
    _recent = [id, ..._recent.where((e) => e != id)].take(_maxRecent).toList();
    notifyListeners();
    await _storage.setRecent(_recent);
  }

  Future<void> clearRecent() async {
    _recent = [];
    notifyListeners();
    await _storage.setRecent(_recent);
  }

  Future<void> setName(String value) async {
    _name = value.trim();
    notifyListeners();
    await _storage.setUserName(_name);
  }

  Future<void> setAvatarPath(String? path) async {
    _avatarPath = path;
    notifyListeners();
    await _storage.setAvatarPath(path);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.setThemeMode(mode);
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    await _storage.setOnboardingDone(true);
  }

  Future<void> resetOnboarding() async {
    _onboardingDone = false;
    await _storage.setOnboardingDone(false);
  }
}
