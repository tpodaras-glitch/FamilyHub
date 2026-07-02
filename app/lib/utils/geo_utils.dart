import 'dart:math';

import '../models/place.dart';

class GeoUtils {
  static double distanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static bool isInsidePlace(double latitude, double longitude, Place place) {
    return distanceMeters(latitude, longitude, place.latitude, place.longitude) <=
        place.radius;
  }

  static Place? findContainingPlace(
    double latitude,
    double longitude,
    List<Place> places,
  ) {
    for (final place in places) {
      if (isInsidePlace(latitude, longitude, place)) {
        return place;
      }
    }
    return null;
  }

  static String generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  static double _toRadians(double degrees) => degrees * pi / 180;
}
