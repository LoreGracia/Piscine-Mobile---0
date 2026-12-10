class City {
  final String name;
  final String? state;
  final String country;
  final double lat;
  final double lon;

  City({
    required this.name,
    this.state,
    required this.country,
    required this.lat,
    required this.lon,
  });

  factory City.fromJson(Map<String, dynamic> json) => City(
    name: json['name'] as String,
    state: json['admin1'] as String?,
    country: json['country'] as String,
    lat: (json['latitude'] as num).toDouble(),
    lon: (json['longitude'] as num).toDouble(),
  );

  String get displayName {
    final region = state ?? '';
    return region.isEmpty ? '$name, $country' : '$name, $region, $country';
  }
}
