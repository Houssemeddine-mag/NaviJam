import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get tomTomApiKey => dotenv.env['TOMTOM_API_KEY'] ?? '';

  static String get openRouteServiceApiKey =>
      dotenv.env['OPENROUTESERVICE_API_KEY'] ?? '';

  static const String tomTomBaseUrl =
      'https://api.tomtom.com/traffic/services/5';
  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';
  static const String openRouteServiceBaseUrl =
      'https://api.openrouteservice.org/v2';

  static String get tomTomTrafficUrl => '$tomTomBaseUrl/incidentDetails';
  static String get nominatimSearchUrl => '$nominatimBaseUrl/search';
  static String get orsDirectionsUrl =>
      '$openRouteServiceBaseUrl/directions/driving-car';

  static const Duration requestTimeout = Duration(seconds: 30);
  static const Duration cacheTimeout = Duration(minutes: 5);

  static const int maxSearchResults = 5;
  static const double searchRadiusKm = 100.0;

  static void validate() {
    if (tomTomApiKey.isEmpty) {
      throw Exception('TOMTOM_API_KEY not found in .env file');
    }
    if (openRouteServiceApiKey.isEmpty) {
      throw Exception('OPENROUTESERVICE_API_KEY not found in .env file');
    }
  }
}
