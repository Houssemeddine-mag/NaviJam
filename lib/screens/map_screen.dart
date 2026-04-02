import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/region.dart';
import '../models/traffic_incident.dart';
import '../models/search_result.dart';
import '../models/alternative_path.dart';
import '../services/traffic_service.dart';
import '../services/geocoding_service.dart';
import '../services/routing_service.dart';
import '../services/location_service.dart';
import '../utils/geo_utils.dart';
import '../config/app_constants.dart';
import '../widgets/traffic_list_bottom_sheet.dart';
import '../widgets/search_bar_widget.dart';
import '../services/storage_service.dart';
import 'settings_screen.dart';
import 'jam_list_screen.dart';

class MapScreen extends StatefulWidget {
  final Region region;

  const MapScreen({super.key, required this.region});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TrafficService _trafficService = TrafficService();
  final GeocodingService _geocodingService = GeocodingService();
  final RoutingService _routingService = RoutingService();
  final LocationService _locationService = LocationService();

  late Region _currentSettingsRegion;
  String _currentMapTheme = 'Standard';

  List<TrafficIncident> _incidents = [];
  List<SearchResult> _searchResults = [];
  final List<SearchResult> _recentSearches = [];
  AlternativePath? _mainPath;
  AlternativePath? _alternativePath;
  List<Polyline> _routePolylines = [];
  LatLng? _currentLocation;
  LatLng? _destination;
  bool _isLoadingTraffic = false;
  bool _isLoadingSearch = false;
  Timer? _searchDebouncer;

  @override
  void initState() {
    super.initState();
    _currentSettingsRegion = widget.region;
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    final storage = await StorageService.getInstance();
    final theme = await storage.getMapTheme();
    if (mounted) {
      setState(() {
        _currentMapTheme = theme;
      });
    }

    final location = await _locationService.getCurrentLocation();
    if (location != null && mounted) {
      setState(() {
        _currentLocation = location;
      });
      _mapController.move(location, 12.0);
    } else {
      _mapController.move(
          _currentSettingsRegion.center, _currentSettingsRegion.defaultZoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildMap(),
          _buildSearchBar(),
          _buildMapControls(),
        ],
      ),
      bottomSheet: _incidents.isNotEmpty || _isLoadingTraffic
          ? TrafficListBottomSheet(
              incidents: _incidents,
              onIncidentTap: _onIncidentTap,
              onRefresh: _refreshTraffic,
              isLoading: _isLoadingTraffic,
            )
          : null,
    );
  }

  String _getMapTileUrl() {
    switch (_currentMapTheme) {
      case 'Light':
        return AppConstants.mapTileUrlLight;
      case 'Dark':
        return AppConstants.mapTileUrlDark;
      case 'Standard':
      default:
        return AppConstants.mapTileUrlStandard;
    }
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentSettingsRegion.center,
        initialZoom: _currentSettingsRegion.defaultZoom,
        minZoom: AppConstants.minMapZoom,
        maxZoom: AppConstants.maxMapZoom,
      ),
      children: [
        TileLayer(
          urlTemplate: _getMapTileUrl(),
          userAgentPackageName: 'com.navijam.app',
        ),
        if (_currentLocation != null) _buildRadarCircle(),
        if (_routePolylines.isNotEmpty)
          PolylineLayer(polylines: _routePolylines),
        if (_incidents.isNotEmpty) _buildAllTrafficPolylines(),
        if (_currentLocation != null) _buildCurrentLocationMarker(),
        if (_destination != null) _buildDestinationMarker(),
      ],
    );
  }

  Widget _buildRadarCircle() {
    return CircleLayer(
      circles: [
        CircleMarker(
          point: _currentLocation!,
          color: Colors.blue.withValues(alpha: 0.1),
          borderStrokeWidth: 1.5,
          borderColor: Colors.blue.withValues(alpha: 0.5),
          useRadiusInMeter: true,
          radius: 15000, // 15km
        ),
      ],
    );
  }

  Widget _buildCurrentLocationMarker() {
    return MarkerLayer(
      markers: [
        Marker(
          point: _currentLocation!,
          width: 40,
          height: 40,
          child: Container(
            decoration: BoxDecoration(
              color: AppConstants.currentLocationColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDestinationMarker() {
    return MarkerLayer(
      markers: [
        Marker(
          point: _destination!,
          width: 40,
          height: 40,
          child: const Icon(
            Icons.location_on,
            size: 40,
            color: AppConstants.destinationColor,
          ),
        ),
      ],
    );
  }

  Color _getTrafficColor(TrafficIncident incident) {
    if (incident.magnitude >= 4 || incident.type == '8') return Colors.black87;
    if (incident.magnitude == 3) return Colors.red;
    if (incident.magnitude == 2) return Colors.orange;
    return Colors.amber;
  }

  Widget _buildAllTrafficPolylines() {
    if (_incidents.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<Polyline> polylines = [];
    for (var incident in _incidents) {
      if (incident.polylineCoordinates != null &&
          incident.polylineCoordinates!.isNotEmpty) {
        polylines.add(
          Polyline(
            points: incident.polylineCoordinates!,
            color: _getTrafficColor(incident).withValues(alpha: 0.8),
            strokeWidth: AppConstants.trafficPolylineWidth + 1.0,
          ),
        );
      }
    }

    return PolylineLayer(polylines: polylines);
  }

  Widget _buildSearchBar() {
    return Positioned(
      top: MediaQuery.of(context).padding.top,
      left: 0,
      right: 0,
      child: SearchBarWidget(
        onLocationSelected: _onLocationSelected,
        onSearchChanged: _onSearchChanged,
        searchResults: _searchResults,
        recentSearches: _recentSearches,
        isLoading: _isLoadingSearch,
      ),
    );
  }

  Widget _buildMapControls() {
    return Positioned(
      right: 16,
      bottom: 100,
      child: Column(
        children: [
          FloatingActionButton.small(
            heroTag: 'zoom_in',
            onPressed: () {
              _mapController.move(
                _mapController.camera.center,
                _mapController.camera.zoom + 1,
              );
            },
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'zoom_out',
            onPressed: () {
              _mapController.move(
                _mapController.camera.center,
                _mapController.camera.zoom - 1,
              );
            },
            child: const Icon(Icons.remove),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'my_location',
            onPressed: _goToCurrentLocation,
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'nearby_jams',
            onPressed: _openNearbyJams,
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            child: const Icon(Icons.traffic),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'settings',
            onPressed: _openSettings,
            child: const Icon(Icons.settings),
          ),
        ],
      ),
    );
  }

  Future<void> _openNearbyJams() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const JamListScreen(),
      ),
    );
  }

  Future<void> _openSettings() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          currentRegion: _currentSettingsRegion,
          currentTheme: _currentMapTheme,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (result['region'] != null) {
          _currentSettingsRegion = result['region'];
          // Clear current search/traffic data if region changed and pan to new region
          _destination = null;
          _searchResults = [];
          _incidents = [];
          _mainPath = null;
          _alternativePath = null;
          _routePolylines = [];
          _mapController.move(_currentSettingsRegion.center,
              _currentSettingsRegion.defaultZoom);
        }

        if (result['theme'] != null) {
          _currentMapTheme = result['theme'];
        }
      });
    }
  }

  Future<void> _onSearchChanged(String query) async {
    if (_searchDebouncer?.isActive ?? false) _searchDebouncer!.cancel();

    if (query.isEmpty) {
      if (mounted) {
        setState(() {
          _searchResults = [];
        });
      }
      return;
    }

    _searchDebouncer = Timer(const Duration(milliseconds: 1000), () async {
      if (!mounted) return;

      setState(() {
        _isLoadingSearch = true;
      });

      try {
        final results = await _geocodingService.searchLocation(
          query,
          _currentSettingsRegion.countryCode,
        );
        if (mounted) {
          setState(() {
            _searchResults = results;
            _isLoadingSearch = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoadingSearch = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Search error: \${e.toString()}')),
          );
        }
      }
    });
  }

  Future<void> _onLocationSelected(SearchResult result) async {
    setState(() {
      _destination = result.location;
      _searchResults = [];
      _mainPath = null;
      _alternativePath = null;
      _routePolylines = [];
    });

    _mapController.move(result.location, 13.0);

    await _fetchTrafficForSearch(result.location);
    if (_currentLocation != null) {
      await _fetchRoutesToDestination(result.location);
    }
  }

  Future<void> _fetchRoutesToDestination(LatLng destination) async {
    if (_currentLocation == null) return;

    try {
      final mainRoute = await _routingService.getAlternativeRoute(
        start: _currentLocation!,
        end: destination,
      );

      List<LatLng> avoidPoints = [];
      TrafficIncident? worstJam;

      for (var inc in _incidents) {
        if (inc.polylineCoordinates != null && inc.isHeavyTraffic) {
          for (var jamPt in inc.polylineCoordinates!) {
            for (var rp in mainRoute.coordinates) {
              if (GeoUtils.calculateDistance(jamPt, rp) < 0.1) {
                if (worstJam == null ||
                    inc.delayMinutes > worstJam.delayMinutes) {
                  worstJam = inc;
                  avoidPoints = inc.polylineCoordinates!.toList();
                }
                break;
              }
            }
          }
        }
      }

      AlternativePath? altPath;
      if (avoidPoints.isNotEmpty) {
        if (avoidPoints.first != avoidPoints.last) {
          avoidPoints.add(avoidPoints.first);
        }
        try {
          altPath = await _routingService.getAlternativeRoute(
            start: _currentLocation!,
            end: destination,
            avoidPoints: avoidPoints,
          );
        } catch (e) {
          altPath = null;
        }
      }

      if (mounted) {
        setState(() {
          _mainPath = mainRoute;
          _alternativePath = altPath;
          _updateRoutePolylines();
        });

        _fitMapToBounds();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load routes: $e')),
        );
      }
    }
  }

  void _updateRoutePolylines() {
    _routePolylines.clear();
    if (_mainPath != null) {
      _routePolylines.addAll(_buildColoredRoute(_mainPath!, false));
    }
    if (_alternativePath != null) {
      _routePolylines.addAll(_buildColoredRoute(_alternativePath!, true));
    }
  }

  List<Polyline> _buildColoredRoute(AlternativePath path, bool isAlternative) {
    if (path.coordinates.isEmpty) return [];

    final List<Polyline> polylines = [];
    List<LatLng> currentSegment = [path.coordinates.first];
    Color currentColor = _getPointColor(path.coordinates.first, isAlternative);

    for (int i = 1; i < path.coordinates.length; i++) {
      final point = path.coordinates[i];
      final pointColor = _getPointColor(point, isAlternative);

      currentSegment.add(point);

      if (pointColor != currentColor || i == path.coordinates.length - 1) {
        polylines.add(Polyline(
          points: List.from(currentSegment),
          color: currentColor,
          strokeWidth:
              isAlternative ? AppConstants.alternativePolylineWidth : 5.0,
        ));

        currentSegment = [point];
        currentColor = pointColor;
      }
    }

    return polylines;
  }

  Color _getPointColor(LatLng point, bool isAlternative) {
    double minHeavyDistance = double.infinity;
    TrafficIncident? closestHeavy;

    for (var incident in _incidents) {
      if (incident.polylineCoordinates == null || !incident.isHeavyTraffic)
        continue;

      for (var jamPoint in incident.polylineCoordinates!) {
        final dist = GeoUtils.calculateDistance(point, jamPoint);
        if (dist < minHeavyDistance) {
          minHeavyDistance = dist;
          closestHeavy = incident;
        }
      }
    }

    // 0.15 km = 150 meters tolerance for GPS/Route matching
    if (minHeavyDistance < 0.15 && closestHeavy != null) {
      if (isAlternative) {
        return closestHeavy.magnitude >= 4 || closestHeavy.type == '8'
            ? Colors.indigo[900]!
            : Colors.indigo;
      } else {
        return _getTrafficColor(closestHeavy);
      }
    }

    return isAlternative ? AppConstants.alternativePathColor : Colors.green;
  }

  void _fitMapToBounds() {
    final points = <LatLng>[];
    if (_currentLocation != null) points.add(_currentLocation!);
    if (_destination != null) points.add(_destination!);
    if (_mainPath != null) points.addAll(_mainPath!.coordinates);
    if (_alternativePath != null) points.addAll(_alternativePath!.coordinates);

    if (points.isNotEmpty) {
      final bounds = LatLngBounds.fromPoints(points);
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.all(50.0),
        ),
      );
    }
  }

  Future<void> _fetchTrafficForSearch(LatLng destination) async {
    setState(() {
      _isLoadingTraffic = true;
    });

    try {
      final bboxDest = GeoUtils.calculate15kmBoundingBox(destination);
      final destIncidents =
          await _trafficService.fetchTrafficIncidents(bboxDest);

      List<TrafficIncident> allIncidents = List.from(destIncidents);

      if (_currentLocation != null) {
        final dist = GeoUtils.calculateDistance(_currentLocation!, destination);
        // Only fetch start point traffic if route is longer than 15km
        if (dist > 15.0) {
          final bboxStart =
              GeoUtils.calculate15kmBoundingBox(_currentLocation!);
          final startIncidents =
              await _trafficService.fetchTrafficIncidents(bboxStart);

          // Deduplicate incidents based on ID
          final existingIds = allIncidents.map((i) => i.id).toSet();
          for (var inc in startIncidents) {
            if (!existingIds.contains(inc.id)) {
              allIncidents.add(inc);
            }
          }
        }
      }

      if (mounted) {
        setState(() {
          _incidents = allIncidents;
          _isLoadingTraffic = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingTraffic = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load traffic: $e')),
        );
      }
    }
  }

  Future<void> _onIncidentTap(TrafficIncident incident) async {
    setState(() {
      _alternativePath = null;
    });

    _mapController.move(incident.location, 15.0);

    if (incident.polylineCoordinates != null &&
        incident.polylineCoordinates!.length >= 2) {
      try {
        final path = await _routingService.getRouteAroundJam(
          jamStart: incident.polylineCoordinates!.first,
          jamEnd: incident.polylineCoordinates!.last,
          jamCoordinates: incident.polylineCoordinates!,
        );

        if (mounted) {
          setState(() {
            _alternativePath = path;
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not find alternative: $e')),
          );
        }
      }
    }
  }

  Future<void> _refreshTraffic() async {
    if (_destination != null) {
      _trafficService.clearCache();
      await _fetchTrafficForSearch(_destination!);
      if (_currentLocation != null) {
        await _fetchRoutesToDestination(_destination!);
      }
    }
  }

  Future<void> _goToCurrentLocation() async {
    final location = await _locationService.getCurrentLocation();
    if (location != null && mounted) {
      setState(() {
        _currentLocation = location;
      });
      _mapController.move(location, 14.0);
    }
  }
}
