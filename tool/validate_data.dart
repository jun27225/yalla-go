// Checks assets/data/cities.json and places.json before a build.
//
//   dart run tool/validate_data.dart
//
// Exits with code 1 if anything is wrong: duplicate IDs, missing required
// fields, unknown cities, coordinates outside Egypt or far from the city,
// missing image files or photo credits, bad phone numbers, URLs or dates.
import 'dart:convert';
import 'dart:io';

import 'package:yalla_go/data/data_validator.dart';

void main() {
  final cities = jsonDecode(File('assets/data/cities.json').readAsStringSync()) as List;
  final places = jsonDecode(File('assets/data/places.json').readAsStringSync()) as List;
  final report = validateData(
    cities: cities,
    places: places,
    assetExists: (path) => File(path).existsSync(),
  );

  final perCity = <String, List<int>>{};
  for (final p in places.cast<Map<String, dynamic>>()) {
    final counts = perCity.putIfAbsent(p['cityId'] as String, () => [0, 0]);
    counts[p['category'] == 'cafe' ? 1 : 0]++;
  }
  stdout.writeln('Cities: ${cities.length}   Places: ${places.length}');
  for (final e in perCity.entries) {
    stdout.writeln('  ${e.key.padRight(12)} ${e.value[0]} restaurants, ${e.value[1]} cafés');
  }
  if (report.errors.isEmpty && report.warnings.isEmpty) {
    stdout.writeln('All checks passed.');
  } else {
    stdout.writeln(report);
  }
  exit(report.ok ? 0 : 1);
}
