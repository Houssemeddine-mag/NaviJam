import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/search_result.dart';
import '../config/api_config.dart';
import '../config/app_constants.dart';
import '../utils/cache_manager.dart';

class GeocodingService {
  final SimpleCache<String, List<SearchResult>> _cache =
      SimpleCache(const Duration(hours: 1));

  DateTime? _lastRequestTime;
  static const Duration _rateLimitDelay = Duration(seconds: 1);

  bool _isRequesting = false;

  Future<List<SearchResult>> searchLocation(String query,
      [String? countryCode]) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final cacheKey =
        '${query.toLowerCase().trim()}_${countryCode?.toLowerCase() ?? 'all'}';
    final cached = _cache.get(cacheKey);
    if (cached != null) {
      return cached;
    }

    // A simple semaphore to queue concurrent requests
    while (_isRequesting) {
      await Future.delayed(const Duration(milliseconds: 100));
    }

    _isRequesting = true;
    await _enforceRateLimit();

    try {
      String urlStr =
          '${ApiConfig.nominatimSearchUrl}?q=${Uri.encodeComponent(query)}'
          '&format=json&limit=${ApiConfig.maxSearchResults}&addressdetails=1';

      if (countryCode != null && countryCode.isNotEmpty) {
        urlStr += '&countrycodes=${countryCode.toLowerCase()}';
      }

      final url = Uri.parse(urlStr);

      final response = await http.get(
        url,
        headers: {
          'User-Agent': AppConstants.nominatimUserAgent,
        },
      ).timeout(ApiConfig.requestTimeout);

      _lastRequestTime = DateTime.now();

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        final results =
            data.map((item) => SearchResult.fromNominatim(item)).toList();

        _cache.put(cacheKey, results);

        return results;
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please wait a moment.');
      } else if (response.statusCode == 403) {
        throw Exception(
            'Access forbidden. The IP might be blocked by Nominatim.');
      } else {
        throw Exception('Failed to search location: \${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching location: $e');
    } finally {
      _isRequesting = false;
    }
  }

  Future<void> _enforceRateLimit() async {
    if (_lastRequestTime != null) {
      final timeSinceLastRequest = DateTime.now().difference(_lastRequestTime!);
      if (timeSinceLastRequest < _rateLimitDelay) {
        final waitTime = _rateLimitDelay - timeSinceLastRequest;
        await Future.delayed(waitTime);
      }
    }
  }

  void clearCache() {
    _cache.clear();
  }
}
