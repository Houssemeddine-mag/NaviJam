import 'package:latlong2/latlong.dart';
import 'package:equatable/equatable.dart';

class TrafficIncident extends Equatable {
  final String id;
  final LatLng location;
  final String streetName;
  final int delayMinutes;
  final double lengthKm;
  final int magnitude;
  final String type;
  final String description;
  final DateTime? startTime;
  final DateTime? endTime;
  final List<LatLng>? polylineCoordinates;

  const TrafficIncident({
    required this.id,
    required this.location,
    required this.streetName,
    required this.delayMinutes,
    required this.lengthKm,
    required this.magnitude,
    required this.type,
    required this.description,
    this.startTime,
    this.endTime,
    this.polylineCoordinates,
  });

  static String _parseDescription(Map<String, dynamic> properties) {
    if (properties['description'] != null) {
      return properties['description'].toString();
    }
    if (properties['events'] != null && properties['events'] is List) {
      final events = properties['events'] as List;
      if (events.isNotEmpty && events[0]['description'] != null) {
        return events[0]['description'].toString();
      }
    }
    return '';
  }

  factory TrafficIncident.fromJson(Map<String, dynamic> json) {
    final properties = json['properties'] ?? {};
    final geometry = json['geometry'] ?? {};
    final coordinates = geometry['coordinates'] as List?;

    LatLng location;
    if (coordinates != null && coordinates.isNotEmpty) {
      location = LatLng(coordinates[1], coordinates[0]);
    } else {
      location = const LatLng(0, 0);
    }

    List<LatLng>? polyline;
    if (geometry['type'] == 'LineString' && coordinates != null) {
      polyline = (coordinates).map((coord) {
        return LatLng(coord[1], coord[0]);
      }).toList();
    }

    return TrafficIncident(
      id: json['id']?.toString() ?? '',
      location: location,
      streetName: properties['from']?.toString() ??
          properties['roadName']?.toString() ??
          'Unknown Road',
      delayMinutes: properties['delay']?.toInt() ?? 0,
      lengthKm: (properties['length']?.toDouble() ?? 0.0) / 1000,
      magnitude: properties['magnitudeOfDelay']?.toInt() ?? 0,
      type: properties['iconCategory']?.toString() ?? 'UNKNOWN',
      description: _parseDescription(properties),
      startTime: properties['startTime'] != null
          ? DateTime.tryParse(properties['startTime'])
          : null,
      endTime: properties['endTime'] != null
          ? DateTime.tryParse(properties['endTime'])
          : null,
      polylineCoordinates: polyline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'location': {
        'lat': location.latitude,
        'lng': location.longitude,
      },
      'streetName': streetName,
      'delayMinutes': delayMinutes,
      'lengthKm': lengthKm,
      'magnitude': magnitude,
      'type': type,
      'description': description,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }

  // TomTom magnitude: 1=Minor, 2=Moderate(Orange), 3=Major(Red), 4=Undefined/Closure
  bool get isHeavyTraffic =>
      magnitude >= 2 || delayMinutes >= 3 || type == '8' || type == '10';

  String get delayText =>
      delayMinutes > 0 ? '+$delayMinutes min' : 'Delay unknown';

  String get lengthText =>
      lengthKm > 0 ? '${lengthKm.toStringAsFixed(1)} km' : 'Length unknown';

  @override
  List<Object?> get props => [
        id,
        location,
        streetName,
        delayMinutes,
        lengthKm,
        magnitude,
        type,
        description,
        startTime,
        endTime,
      ];
}
