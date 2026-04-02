import 'package:latlong2/latlong.dart';
import 'package:equatable/equatable.dart';

class Region extends Equatable {
  final String id;
  final String name;
  final String countryCode;
  final LatLng center;
  final double defaultZoom;
  final String flagEmoji;

  const Region({
    required this.id,
    required this.name,
    required this.countryCode,
    required this.center,
    required this.defaultZoom,
    required this.flagEmoji,
  });

  static final List<Region> predefinedRegions = [
    const Region(
      id: 'algeria',
      name: 'Algeria',
      countryCode: 'DZ',
      center: LatLng(28.0339, 1.6596),
      defaultZoom: 6.0,
      flagEmoji: '🇩🇿',
    ),
    const Region(
      id: 'tunisia',
      name: 'Tunisia',
      countryCode: 'TN',
      center: LatLng(33.8869, 9.5375),
      defaultZoom: 6.5,
      flagEmoji: '🇹🇳',
    ),
    const Region(
      id: 'us',
      name: 'United States',
      countryCode: 'US',
      center: LatLng(37.0902, -95.7129),
      defaultZoom: 4.0,
      flagEmoji: '🇺🇸',
    ),
    const Region(
      id: 'uk',
      name: 'United Kingdom',
      countryCode: 'GB',
      center: LatLng(51.5074, -0.1278),
      defaultZoom: 6.0,
      flagEmoji: '🇬🇧',
    ),
    const Region(
      id: 'france',
      name: 'France',
      countryCode: 'FR',
      center: LatLng(48.8566, 2.3522),
      defaultZoom: 6.0,
      flagEmoji: '🇫🇷',
    ),
    const Region(
      id: 'germany',
      name: 'Germany',
      countryCode: 'DE',
      center: LatLng(51.1657, 10.4515),
      defaultZoom: 6.0,
      flagEmoji: '🇩🇪',
    ),
    const Region(
      id: 'canada',
      name: 'Canada',
      countryCode: 'CA',
      center: LatLng(56.1304, -106.3468),
      defaultZoom: 4.0,
      flagEmoji: '🇨🇦',
    ),
    const Region(
      id: 'australia',
      name: 'Australia',
      countryCode: 'AU',
      center: LatLng(-25.2744, 133.7751),
      defaultZoom: 4.0,
      flagEmoji: '🇦🇺',
    ),
    const Region(
      id: 'japan',
      name: 'Japan',
      countryCode: 'JP',
      center: LatLng(36.2048, 138.2529),
      defaultZoom: 6.0,
      flagEmoji: '🇯🇵',
    ),
    const Region(
      id: 'india',
      name: 'India',
      countryCode: 'IN',
      center: LatLng(20.5937, 78.9629),
      defaultZoom: 5.0,
      flagEmoji: '🇮🇳',
    ),
    const Region(
      id: 'brazil',
      name: 'Brazil',
      countryCode: 'BR',
      center: LatLng(-14.2350, -51.9253),
      defaultZoom: 4.0,
      flagEmoji: '🇧🇷',
    ),
    const Region(
      id: 'spain',
      name: 'Spain',
      countryCode: 'ES',
      center: LatLng(40.4637, -3.7492),
      defaultZoom: 6.0,
      flagEmoji: '🇪🇸',
    ),
  ];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'countryCode': countryCode,
      'center': {
        'lat': center.latitude,
        'lng': center.longitude,
      },
      'defaultZoom': defaultZoom,
      'flagEmoji': flagEmoji,
    };
  }

  factory Region.fromJson(Map<String, dynamic> json) {
    final centerData = json['center'];
    return Region(
      id: json['id'],
      name: json['name'],
      countryCode: json['countryCode'],
      center: LatLng(centerData['lat'], centerData['lng']),
      defaultZoom: json['defaultZoom']?.toDouble() ?? 6.0,
      flagEmoji: json['flagEmoji'] ?? '🌍',
    );
  }

  @override
  List<Object?> get props =>
      [id, name, countryCode, center, defaultZoom, flagEmoji];
}
