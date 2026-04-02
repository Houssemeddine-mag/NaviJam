import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'NaviJam';
  static const String appVersion = '1.0.0';

  static const double defaultMapZoom = 12.0;
  static const double minMapZoom = 3.0;
  static const double maxMapZoom = 18.0;

  static const double searchRadiusKm = 100.0;
  static const int heavyTrafficMagnitude = 3;
  static const int heavyTrafficDelayMinutes = 10;

  static const Duration cacheDuration = Duration(minutes: 5);
  static const Duration locationUpdateInterval = Duration(seconds: 10);

  static const String prefsKeySelectedRegion = 'selected_region';
  static const String prefsKeyMapTheme = 'map_theme';
  static const String prefsKeyRecentSearches = 'recent_searches';
  static const String prefsKeyHasSeenRegionSelector =
      'has_seen_region_selector';

  static const int maxRecentSearches = 10;

  static const String mapTileUrlStandard =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String mapTileUrlLight =
      'https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}@2x.png';
  static const String mapTileUrlDark =
      'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png';

  static const String mapAttribution = '© OpenStreetMap contributors';

  static const Color trafficJamColor = Colors.red;
  static const Color alternativePathColor = Colors.green;
  static const Color currentLocationColor = Colors.blue;
  static const Color destinationColor = Colors.orange;

  static const double trafficPolylineWidth = 5.0;
  static const double alternativePolylineWidth = 4.0;

  static const String nominatimUserAgent =
      'NaviJam/1.0.0 (contact: info@navijamapp.com)';
}
