import 'dart:math';
import 'package:latlong2/latlong.dart';
import '../models/bounding_box.dart';

class GeoUtils {
  static const double earthRadiusKm = 6371.0;

  static BoundingBox calculate15kmBoundingBox(LatLng center) {
    const double radiusKm = 15.0;

    // TomTom API limits the width and height of the bounding box to exactly 0.5 degrees.
    // So we clamp the delta to 0.24 to ensure max difference is 0.48 degrees (under the 0.5 limit constraint limit)
    double latDelta = radiusKm / 111.0;
    if (latDelta > 0.24) latDelta = 0.24;

    double lonDelta = radiusKm / (111.0 * cos(center.latitude * pi / 180));
    if (lonDelta > 0.24) lonDelta = 0.24;

    return BoundingBox(
      minLat: center.latitude - latDelta,
      minLon: center.longitude - lonDelta,
      maxLat: center.latitude + latDelta,
      maxLon: center.longitude + lonDelta,
    );
  }

  static double calculateDistance(LatLng point1, LatLng point2) {
    final double lat1Rad = point1.latitude * pi / 180;
    final double lat2Rad = point2.latitude * pi / 180;
    final double deltaLat = (point2.latitude - point1.latitude) * pi / 180;
    final double deltaLon = (point2.longitude - point1.longitude) * pi / 180;

    final double a = sin(deltaLat / 2) * sin(deltaLat / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(deltaLon / 2) * sin(deltaLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusKm * c;
  }

  static String formatDistance(double distanceKm) {
    if (distanceKm < 1.0) {
      return '${(distanceKm * 1000).toStringAsFixed(0)} m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }

  static LatLng calculateMidpoint(LatLng point1, LatLng point2) {
    final double lat1Rad = point1.latitude * pi / 180;
    final double lon1Rad = point1.longitude * pi / 180;
    final double lat2Rad = point2.latitude * pi / 180;
    final double lon2Rad = point2.longitude * pi / 180;

    final double bx = cos(lat2Rad) * cos(lon2Rad - lon1Rad);
    final double by = cos(lat2Rad) * sin(lon2Rad - lon1Rad);

    final double lat3Rad = atan2(
      sin(lat1Rad) + sin(lat2Rad),
      sqrt((cos(lat1Rad) + bx) * (cos(lat1Rad) + bx) + by * by),
    );

    final double lon3Rad = lon1Rad + atan2(by, cos(lat1Rad) + bx);

    return LatLng(lat3Rad * 180 / pi, lon3Rad * 180 / pi);
  }

  static List<LatLng> generateCirclePoints(LatLng center, double radiusKm,
      {int points = 64}) {
    final List<LatLng> circlePoints = [];

    for (int i = 0; i <= points; i++) {
      final double angle = (i * 360 / points) * pi / 180;
      final double dx = radiusKm * cos(angle);
      final double dy = radiusKm * sin(angle);

      final double deltaLat = dy / 111.0;
      final double deltaLon = dx / (111.0 * cos(center.latitude * pi / 180));

      circlePoints.add(LatLng(
        center.latitude + deltaLat,
        center.longitude + deltaLon,
      ));
    }

    return circlePoints;
  }
}
