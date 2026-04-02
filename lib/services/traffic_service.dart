import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/traffic_incident.dart';
import '../models/bounding_box.dart';
import '../config/api_config.dart';
import '../utils/cache_manager.dart';

class TrafficService {
  final SimpleCache<String, List<TrafficIncident>> _cache =
      SimpleCache(ApiConfig.cacheTimeout);

  Future<List<TrafficIncident>> fetchTrafficIncidents(
      BoundingBox boundingBox) async {
    final cacheKey = boundingBox.toTomTomFormat();

    final cached = _cache.get(cacheKey);
    if (cached != null) {
      return cached;
    }

    try {
      final queryParams = {
        'bbox': boundingBox.toTomTomFormat(),
        'key': ApiConfig.tomTomApiKey.trim(),
        'fields':
            '{incidents{type,geometry{type,coordinates},properties{iconCategory,magnitudeOfDelay,delay,from,to,length,events{description},startTime,endTime}}}'
      };

      final url = Uri.parse(ApiConfig.tomTomTrafficUrl)
          .replace(queryParameters: queryParams);

      final response = await http.get(url).timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final incidents = _parseIncidents(data);

        final heavyIncidents =
            incidents.where((incident) => incident.isHeavyTraffic).toList();

        _cache.put(cacheKey, heavyIncidents);

        return heavyIncidents;
      } else if (response.statusCode == 403) {
        throw Exception('Invalid TomTom API key or quota exceeded');
      } else {
        throw Exception('Failed to fetch traffic data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching traffic incidents: $e');
    }
  }

  List<TrafficIncident> _parseIncidents(Map<String, dynamic> data) {
    final incidents = <TrafficIncident>[];

    if (data['incidents'] != null) {
      final incidentsList = data['incidents'] as List;

      for (var incidentData in incidentsList) {
        try {
          incidents.add(TrafficIncident.fromJson(incidentData));
        } catch (e) {
          continue;
        }
      }
    }

    return incidents;
  }

  void clearCache() {
    _cache.clear();
  }

  bool hasCachedData(BoundingBox boundingBox) {
    return _cache.containsKey(boundingBox.toTomTomFormat());
  }
}
