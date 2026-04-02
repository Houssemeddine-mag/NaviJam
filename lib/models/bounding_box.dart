import 'package:equatable/equatable.dart';

class BoundingBox extends Equatable {
  final double minLat;
  final double minLon;
  final double maxLat;
  final double maxLon;

  const BoundingBox({
    required this.minLat,
    required this.minLon,
    required this.maxLat,
    required this.maxLon,
  });

  String toTomTomFormat() {
    return '$minLon,$minLat,$maxLon,$maxLat';
  }

  String toOpenRouteServiceFormat() {
    return '[[$minLon,$minLat],[$maxLon,$maxLat]]';
  }

  Map<String, dynamic> toJson() {
    return {
      'minLat': minLat,
      'minLon': minLon,
      'maxLat': maxLat,
      'maxLon': maxLon,
    };
  }

  factory BoundingBox.fromJson(Map<String, dynamic> json) {
    return BoundingBox(
      minLat: json['minLat']?.toDouble() ?? 0.0,
      minLon: json['minLon']?.toDouble() ?? 0.0,
      maxLat: json['maxLat']?.toDouble() ?? 0.0,
      maxLon: json['maxLon']?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [minLat, minLon, maxLat, maxLon];

  @override
  String toString() {
    return 'BoundingBox(minLat: $minLat, minLon: $minLon, maxLat: $maxLat, maxLon: $maxLon)';
  }
}
