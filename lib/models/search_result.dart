import 'package:latlong2/latlong.dart';
import 'package:equatable/equatable.dart';

class SearchResult extends Equatable {
  final String displayName;
  final LatLng location;
  final String? street;
  final String? city;
  final String? country;
  final Map<String, dynamic>? rawData;

  const SearchResult({
    required this.displayName,
    required this.location,
    this.street,
    this.city,
    this.country,
    this.rawData,
  });

  factory SearchResult.fromNominatim(Map<String, dynamic> json) {
    final address = json['address'] ?? {};

    return SearchResult(
      displayName: json['display_name'] ?? 'Unknown Location',
      location: LatLng(
        double.parse(json['lat']?.toString() ?? '0'),
        double.parse(json['lon']?.toString() ?? '0'),
      ),
      street: address['road'] ?? address['street'],
      city: address['city'] ?? address['town'] ?? address['village'],
      country: address['country'],
      rawData: json,
    );
  }

  String get shortName {
    if (street != null && city != null) {
      return '$street, $city';
    }
    if (city != null) {
      return city!;
    }
    return displayName;
  }

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'location': {
        'lat': location.latitude,
        'lng': location.longitude,
      },
      'street': street,
      'city': city,
      'country': country,
    };
  }

  @override
  List<Object?> get props => [displayName, location, street, city, country];
}
