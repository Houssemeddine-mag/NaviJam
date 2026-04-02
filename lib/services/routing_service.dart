import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/alternative_path.dart';
import '../config/api_config.dart';

class RoutingService {
  Future<AlternativePath> getAlternativeRoute({
    required LatLng start,
    required LatLng end,
    List<LatLng>? avoidPoints,
  }) async {
    try {
      final coordinates = [
        [start.longitude, start.latitude],
        [end.longitude, end.latitude],
      ];

      final Map<String, dynamic> body = {
        'coordinates': coordinates,
      };

      if (avoidPoints != null && avoidPoints.isNotEmpty) {
        body['options'] = {
          'avoid_polygons': _createAvoidPolygon(avoidPoints),
        };
      }

      final url = Uri.parse(ApiConfig.orsDirectionsUrl);

      final response = await http
          .post(
            url,
            headers: {
              'Authorization': ApiConfig.openRouteServiceApiKey,
              'Content-Type': 'application/json',
            },
            body: json.encode(body),
          )
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return AlternativePath.fromOpenRouteService(data);
      } else if (response.statusCode == 401) {
        throw Exception('Invalid OpenRouteService API key');
      } else if (response.statusCode == 403) {
        throw Exception('OpenRouteService quota exceeded');
      } else {
        throw Exception('Failed to get route: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting alternative route: $e');
    }
  }

  Map<String, dynamic> _createAvoidPolygon(List<LatLng> points) {
    final polygonPoints = points.map((point) {
      return [point.longitude, point.latitude];
    }).toList();

    return {
      'type': 'Polygon',
      'coordinates': [polygonPoints],
    };
  }

  Future<AlternativePath> getRouteAroundJam({
    required LatLng jamStart,
    required LatLng jamEnd,
    required List<LatLng> jamCoordinates,
  }) async {
    try {
      return await getAlternativeRoute(
        start: jamStart,
        end: jamEnd,
        avoidPoints: jamCoordinates,
      );
    } catch (e) {
      return getAlternativeRoute(
        start: jamStart,
        end: jamEnd,
      );
    }
  }
}
