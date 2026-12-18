import 'place.dart';

class City {
  const City({
    required this.id,
    required this.name,
    required this.tagline,
    required this.image,
    this.lat,
    this.lng,
    this.imageCredit,
  });

  final String id;
  final String name;
  final String tagline;
  final String image;

  /// City centre, used by data validation to check that places are nearby.
  final double? lat;
  final double? lng;
  final PhotoCredit? imageCredit;

  factory City.fromJson(Map<String, dynamic> json) {
    final image = json['image'] as String? ?? '';
    final credit = json['imageCredit'] as Map<String, dynamic>?;
    return City(
      id: json['id'] as String,
      name: json['name'] as String,
      tagline: json['tagline'] as String? ?? '',
      image: image,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      imageCredit: credit == null ? null : PhotoCredit.fromJson({...credit, 'path': image}),
    );
  }
}
