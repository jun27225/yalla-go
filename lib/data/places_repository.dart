import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/city.dart';
import '../models/place.dart';

/// Loads the static restaurant & café content bundled as local JSON assets.
class PlacesRepository {
  PlacesRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<List<City>> loadCities() async {
    final raw = await _bundle.loadString('assets/data/cities.json');
    return (jsonDecode(raw) as List)
        .map((e) => City.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Place>> loadPlaces() async {
    final raw = await _bundle.loadString('assets/data/places.json');
    return (jsonDecode(raw) as List)
        .map((e) => Place.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
