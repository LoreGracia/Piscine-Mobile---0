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

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String,
      state: json['state'] as String?, // puede ser null
      country: json['country'] as String,
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }

  String get displayName {
    final region = state ?? '';
    return region.isEmpty ? '$name, $country' : '$name, $region, $country';
  }
}
