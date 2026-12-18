import 'package:flutter/foundation.dart';

import '../data/places_repository.dart';
import '../models/city.dart';
import '../models/place.dart';
import '../models/place_filter.dart';

/// Static catalogue of cities & places, plus the Explore tab's filter state.
class PlacesProvider extends ChangeNotifier {
  PlacesProvider(this._repository);

  final PlacesRepository _repository;

  List<City> _cities = const [];
  List<Place> _places = const [];
  bool _loaded = false;
  PlaceFilter _exploreFilter = const PlaceFilter();

  bool get loaded => _loaded;
  List<City> get cities => _cities;
  List<Place> get places => _places;
  PlaceFilter get exploreFilter => _exploreFilter;
  List<Place> get explorePlaces => _exploreFilter.apply(_places);

  Future<void> load() async {
    if (_loaded) return;
    final results = await Future.wait([_repository.loadCities(), _repository.loadPlaces()]);
    _cities = results[0] as List<City>;
    _places = results[1] as List<Place>;
    _loaded = true;
    notifyListeners();
  }

  void setExploreFilter(PlaceFilter filter) {
    _exploreFilter = filter;
    notifyListeners();
  }

  void selectCity(String? cityId) => setExploreFilter(_exploreFilter.copyWith(cityId: () => cityId));

  Place? placeById(String id) {
    for (final p in _places) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Place> placesByIds(List<String> ids) =>
      ids.map(placeById).whereType<Place>().toList();

  City? cityById(String? id) {
    for (final c in _cities) {
      if (c.id == id) return c;
    }
    return null;
  }

  String cityName(String id) => cityById(id)?.name ?? id;

  int placeCountInCity(String cityId) => _places.where((p) => p.cityId == cityId).length;

  /// Editor-picked places (the "featured" flag in places.json), in file order.
  /// This is a manual selection, not a popularity ranking.
  List<Place> get popular => _places.where((p) => p.featured).toList();

  /// Highest verified ratings first. Places without a verified rating are left out.
  List<Place> topRated({int limit = 5}) =>
      (_places.where((p) => p.rating != null).toList()..sort((a, b) => b.rating!.compareTo(a.rating!)))
          .take(limit)
          .toList();

  /// All distinct cuisine / style tags, in first-seen order.
  List<String> get tags {
    final seen = <String>[];
    for (final p in _places) {
      for (final t in p.tags) {
        if (!seen.contains(t)) seen.add(t);
      }
    }
    return seen;
  }
}
