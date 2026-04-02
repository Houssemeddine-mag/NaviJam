import 'package:latlong2/latlong.dart';
import 'package:equatable/equatable.dart';

class AlternativePath extends Equatable {
  final List<LatLng> coordinates;
  final double distanceKm;
  final int durationMinutes;
  final String summary;
  final double? timeSavedMinutes;

  const AlternativePath({
    required this.coordinates,
    required this.distanceKm,
    required this.durationMinutes,
    this.summary = '',
    this.timeSavedMinutes,
  });

  factory AlternativePath.fromOpenRouteService(Map<String, dynamic> json) {
    final routes = json['routes'] as List?;
    if (routes == null || routes.isEmpty) {
      throw Exception('No routes found in response');
    }

    final route = routes[0];
    final geometry = route['geometry'];
    final coordinates = _decodePolyline(geometry);

    final summary = route['summary'] ?? {};
    final distance = (summary['distance']?.toDouble() ?? 0.0) / 1000;
    final duration = (summary['duration']?.toInt() ?? 0) ~/ 60;

    return AlternativePath(
      coordinates: coordinates,
      distanceKm: distance,
      durationMinutes: duration,
      summary: route['summary']?.toString() ?? '',
    );
  }

  static List<LatLng> _decodePolyline(String encoded) {
    final List<LatLng> points = [];
    int index = 0;
    final int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }

    return points;
  }

  String get distanceText => '${distanceKm.toStringAsFixed(1)} km';

  String get durationText => durationMinutes > 60
      ? '${(durationMinutes / 60).toStringAsFixed(1)} hr'
      : '$durationMinutes min';

  String get timeSavedText => timeSavedMinutes != null
      ? 'Saves ${timeSavedMinutes!.toStringAsFixed(0)} min'
      : '';

  Map<String, dynamic> toJson() {
    return {
      'coordinates': coordinates
          .map((c) => {'lat': c.latitude, 'lng': c.longitude})
          .toList(),
      'distanceKm': distanceKm,
      'durationMinutes': durationMinutes,
      'summary': summary,
      'timeSavedMinutes': timeSavedMinutes,
    };
  }

  @override
  List<Object?> get props => [
        coordinates,
        distanceKm,
        durationMinutes,
        summary,
        timeSavedMinutes,
      ];
}
