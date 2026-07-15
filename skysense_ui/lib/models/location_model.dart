/// Model for search/autocomplete results from WeatherAPI /search.json
class LocationModel {
  final int id;
  final String name;
  final String region;
  final String country;
  final double lat;
  final double lon;
  final String url;

  const LocationModel({
    required this.id,
    required this.name,
    required this.region,
    required this.country,
    required this.lat,
    required this.lon,
    required this.url,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      region: json['region'] as String? ?? '',
      country: json['country'] as String? ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lon: (json['lon'] as num?)?.toDouble() ?? 0.0,
      url: json['url'] as String? ?? '',
    );
  }

  /// Display string for search suggestions: "City, Region, Country"
  String get displayName {
    final parts = <String>[name];
    if (region.isNotEmpty) parts.add(region);
    if (country.isNotEmpty) parts.add(country);
    return parts.join(', ');
  }

  /// Query string to fetch weather: "lat,lon" for precise results
  String get query => '$lat,$lon';
}

/// Parse a list of search results
List<LocationModel> parseLocationResults(List<dynamic> json) {
  return json
      .map((item) => LocationModel.fromJson(item as Map<String, dynamic>))
      .toList();
}
