import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geo;
import '../core/utils/location_helper.dart';

/// Service for GPS location and reverse geocoding
class LocationService {
  /// Get the current device position (may return null if denied)
  Future<Position?> getCurrentPosition() async {
    return LocationHelper.getCurrentPosition();
  }

  /// Convert GPS coords to a query string "lat,lon" for the weather API
  String positionToQuery(Position position) {
    return '${position.latitude},${position.longitude}';
  }

  /// Reverse geocode a position to get city, region, country
  Future<LocationInfo> reverseGeocode(Position position) async {
    try {
      final geocoding = geo.Geocoding();
      final placemarks = await geocoding.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return LocationInfo(
          city: place.locality ?? place.subAdministrativeArea ?? 'Unknown',
          region: place.administrativeArea ?? '',
          country: place.country ?? '',
        );
      }
    } catch (_) {
      // Geocoding failed — fallback handled by caller
    }

    return const LocationInfo(
      city: 'Unknown',
      region: '',
      country: '',
    );
  }

  /// Check if location permission is already granted
  Future<bool> hasPermission() async {
    return LocationHelper.hasPermission();
  }
}

/// Simple data class for reverse-geocoded location info
class LocationInfo {
  final String city;
  final String region;
  final String country;

  const LocationInfo({
    required this.city,
    required this.region,
    required this.country,
  });

  String get displayName {
    final parts = <String>[city];
    if (region.isNotEmpty) parts.add(region);
    if (country.isNotEmpty) parts.add(country);
    return parts.join(', ');
  }
}
