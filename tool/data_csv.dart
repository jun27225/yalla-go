// Spreadsheet round-trip for the local data, so the team can fill in missing
// information in Excel / Google Sheets instead of editing JSON by hand.
//
//   dart run tool/data_csv.dart export            -> data_entry/places.csv + data_entry/menu_items.csv
//   dart run tool/data_csv.dart import --dry-run  -> shows what would change
//   dart run tool/data_csv.dart import            -> writes assets/data/places.json, then validates it
//
// Rules used by `import`:
// * A row whose id already exists updates that place. An EMPTY cell keeps the
//   current value; to delete a value, write  -  (a single dash).
// * A row with a new id adds a new place (all required columns must be filled).
// * Rows whose id starts with EXAMPLE are ignored (they are only there to show the format).
// * menu_items.csv replaces the whole menu of every place that appears in it.
// Save the CSV files as "CSV UTF-8" so Arabic text is kept.
import 'dart:convert';
import 'dart:io';

import 'package:yalla_go/data/data_validator.dart';

const placesJson = 'assets/data/places.json';
const citiesJson = 'assets/data/cities.json';
const outDir = 'data_entry';

const placeColumns = [
  'id', 'name', 'localName', 'cityId', 'category', 'district', 'address', 'lat', 'lng', 'tags', //
  'description', 'phone', 'website', 'menuUrl', 'openingHours', //
  'rating', 'reviewCount', 'ratingSource', 'ratingCheckedOn', 'priceLevel', 'avgPrice', //
  'lastVerified', 'verifiedBy', 'notes',
];
const menuColumns = ['placeId', 'category', 'name', 'description', 'price', 'type', 'menuSource', 'menuCheckedOn'];

void main(List<String> args) {
  if (args.isEmpty || !['export', 'import'].contains(args.first)) {
    stderr.writeln('Usage: dart run tool/data_csv.dart export | import [--dry-run]');
    exit(64);
  }
  args.first == 'export' ? _export() : _import(dryRun: args.contains('--dry-run'));
}

// ---------------------------------------------------------------- export ----

void _export() {
  final places = (jsonDecode(File(placesJson).readAsStringSync()) as List).cast<Map<String, dynamic>>();
  Directory(outDir).createSync(recursive: true);

  final rows = <List<String>>[
    placeColumns,
    [
      'EXAMPLE-cai-sample', 'EXAMPLE – Sample Café (not a real place)', 'مثال', 'cairo', 'cafe', 'Zamalek',
      '12 Example St', '30.0612', '31.2197', 'Coffee; Desserts', 'Short description written by the team.',
      '+201001234567', 'https://example.com', 'https://example.com/menu',
      'Sat–Thu: 9 AM – 11 PM | Fri: 1 PM – 11 PM', '4.3', '1250', 'Google Maps (checked by hand)', '2026-12-20',
      '2', '350', '2026-12-20', 'Team member name', 'EXAMPLE row – ignored by the import',
    ],
  ];
  for (final p in places) {
    rows.add([
      for (final c in placeColumns)
        switch (c) {
          'tags' => ((p['tags'] as List?) ?? const []).join('; '),
          'openingHours' => _hoursToText(p),
          'verifiedBy' || 'notes' => '',
          _ => '${p[c] ?? ''}',
        },
    ]);
  }
  _writeCsv('$outDir/places.csv', rows);

  final menuRows = <List<String>>[
    menuColumns,
    [
      'EXAMPLE-cai-sample', 'Hot Drinks', 'Turkish Coffee', 'Single, medium sugar', '45', 'drink',
      'Official printed menu (photo taken by the team)', '2026-12-20',
    ],
  ];
  for (final p in places) {
    for (final m in ((p['menu'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
      menuRows.add([
        p['id'] as String, '${m['category'] ?? ''}', '${m['name']}', '${m['description'] ?? ''}', '${m['price']}',
        '${m['type'] ?? 'food'}', '${p['menuSource'] ?? ''}', '${p['menuCheckedOn'] ?? ''}',
      ]);
    }
  }
  _writeCsv('$outDir/menu_items.csv', menuRows);
  stdout.writeln('Wrote $outDir/places.csv (${rows.length - 2} places) and '
      '$outDir/menu_items.csv (${menuRows.length - 2} menu items).');
}

String _hoursToText(Map<String, dynamic> p) {
  final hours = ((p['openingHours'] as List?) ?? const []).cast<Map<String, dynamic>>();
  return hours.map((h) => '${h['days']}: ${h['hours']}').join(' | ');
}

// ---------------------------------------------------------------- import ----

void _import({required bool dryRun}) {
  final places = (jsonDecode(File(placesJson).readAsStringSync()) as List).cast<Map<String, dynamic>>();
  final byId = {for (final p in places) p['id'] as String: p};
  final changes = <String>[];

  final placesCsv = File('$outDir/places.csv');
  if (placesCsv.existsSync()) {
    final table = _readCsv(placesCsv);
    final header = table.first;
    for (final row in table.skip(1)) {
      final cells = {for (var i = 0; i < header.length; i++) header[i].trim(): i < row.length ? row[i].trim() : ''};
      final id = cells['id'] ?? '';
      if (id.isEmpty || id.startsWith('EXAMPLE')) continue;
      final place = byId[id];
      if (place == null) {
        final created = <String, dynamic>{
          'id': id, 'tags': <String>[], 'featured': false, 'images': <String>[], 'photoCredits': <dynamic>[],
          'openingHours': <dynamic>[], 'menu': <dynamic>[], 'rating': null, 'reviewCount': null, 'priceLevel': null,
          'avgPrice': null,
          'source': {'name': cells['verifiedBy']?.isNotEmpty == true ? 'Checked by ${cells['verifiedBy']}' : 'Yalla Go team', 'license': 'Collected by the team'},
        };
        _apply(created, cells, changes, isNew: true);
        places.add(created);
        byId[id] = created;
        changes.add('+ added $id');
      } else {
        _apply(place, cells, changes, isNew: false);
      }
    }
  }

  final menuCsv = File('$outDir/menu_items.csv');
  if (menuCsv.existsSync()) {
    final table = _readCsv(menuCsv);
    final header = table.first.map((h) => h.trim()).toList();
    final menus = <String, List<Map<String, String>>>{};
    for (final row in table.skip(1)) {
      final cells = {for (var i = 0; i < header.length; i++) header[i]: i < row.length ? row[i].trim() : ''};
      final placeId = cells['placeId'] ?? '';
      if (placeId.isEmpty || placeId.startsWith('EXAMPLE')) continue;
      menus.putIfAbsent(placeId, () => []).add(cells);
    }
    for (final e in menus.entries) {
      final place = byId[e.key];
      if (place == null) {
        changes.add('! menu_items.csv: unknown placeId "${e.key}" (skipped)');
        continue;
      }
      final items = [
        for (final (i, m) in e.value.indexed)
          {
            'id': '${e.key}-m${(i + 1).toString().padLeft(3, '0')}',
            'name': m['name'],
            'description': m['description'] ?? '',
            'price': num.tryParse(m['price'] ?? '') ?? 0,
            'category': (m['category'] ?? '').isEmpty ? 'Menu' : m['category'],
            'type': m['type'] == 'drink' ? 'drink' : 'food',
            'image': null,
          },
      ];
      final before = jsonEncode(place['menu']);
      place['menu'] = items;
      final source = e.value.map((m) => m['menuSource'] ?? '').firstWhere((s) => s.isNotEmpty, orElse: () => '');
      final checked = e.value.map((m) => m['menuCheckedOn'] ?? '').firstWhere((s) => s.isNotEmpty, orElse: () => '');
      if (source.isNotEmpty) place['menuSource'] = source;
      if (checked.isNotEmpty) place['menuCheckedOn'] = checked;
      if (before != jsonEncode(items)) changes.add('~ ${e.key}: menu now has ${items.length} items');
    }
  }

  final report = validateData(
    cities: jsonDecode(File(citiesJson).readAsStringSync()) as List,
    places: places,
    assetExists: (path) => File(path).existsSync(),
  );
  stdout.writeln(changes.isEmpty ? 'No changes.' : changes.join('\n'));
  if (!report.ok) {
    stdout.writeln('\nThe data has problems, so places.json was NOT changed:\n$report');
    exit(1);
  }
  if (dryRun) {
    stdout.writeln('\nDry run: nothing written. Run again without --dry-run to save.');
    return;
  }
  File(placesJson).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(places)}\n');
  stdout.writeln('\nSaved $placesJson (${places.length} places). Validation passed.');
}

void _apply(Map<String, dynamic> place, Map<String, String> cells, List<String> changes, {required bool isNew}) {
  final id = place['id'];
  void set(String key, Object? value) {
    if (jsonEncode(place[key]) != jsonEncode(value)) {
      if (!isNew) changes.add('~ $id: $key = ${value ?? '(removed)'}');
      place[key] = value;
    }
  }

  for (final c in placeColumns) {
    final raw = cells[c];
    if (raw == null || raw.isEmpty || c == 'id' || c == 'verifiedBy' || c == 'notes') continue;
    final clear = raw == '-';
    switch (c) {
      case 'lat' || 'lng':
        if (!clear) set(c, double.tryParse(raw));
      case 'rating':
        set(c, clear ? null : double.tryParse(raw));
      case 'reviewCount' || 'priceLevel' || 'avgPrice':
        set(c, clear ? null : int.tryParse(raw.replaceAll(',', '')));
      case 'tags':
        set(c, clear ? <String>[] : raw.split(';').map((t) => t.trim()).where((t) => t.isNotEmpty).toList());
      case 'openingHours':
        set(c, clear ? <dynamic>[] : _parseHours(raw));
      default:
        set(c, clear ? null : raw);
    }
  }
}

List<Map<String, String>> _parseHours(String text) => [
      for (final part in text.split('|').map((s) => s.trim()).where((s) => s.isNotEmpty))
        if (part.indexOf(': ') case final i when i > 0)
          {'days': part.substring(0, i).trim(), 'hours': part.substring(i + 2).trim()}
        else
          {'days': 'Hours', 'hours': part},
    ];

// ------------------------------------------------------------------- CSV ----

void _writeCsv(String path, List<List<String>> rows) {
  String cell(String v) => RegExp(r'[",\n\r]').hasMatch(v) ? '"${v.replaceAll('"', '""')}"' : v;
  // BOM so Excel opens the file as UTF-8 (Arabic text stays readable).
  File(path).writeAsStringSync('\uFEFF${rows.map((r) => r.map(cell).join(',')).join('\r\n')}\r\n');
}

List<List<String>> _readCsv(File file) {
  var text = file.readAsStringSync();
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  // Excel in some locales saves with ; instead of ,
  final firstLine = text.split('\n').first;
  final sep = firstLine.split(';').length > firstLine.split(',').length ? ';' : ',';
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (quoted) {
      if (ch == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(ch);
      }
    } else if (ch == '"') {
      quoted = true;
    } else if (ch == sep) {
      row.add(cell.toString());
      cell.clear();
    } else if (ch == '\n' || ch == '\r') {
      if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      if (row.any((c) => c.isNotEmpty)) rows.add(row);
      row = <String>[];
    } else {
      cell.write(ch);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    if (row.any((c) => c.isNotEmpty)) rows.add(row);
  }
  return rows;
}
