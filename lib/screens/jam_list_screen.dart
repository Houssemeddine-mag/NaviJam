import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/traffic_incident.dart';
import '../services/traffic_service.dart';
import '../services/location_service.dart';
import '../utils/geo_utils.dart';
import '../utils/formatters.dart';

class JamListScreen extends StatefulWidget {
  const JamListScreen({super.key});

  @override
  State<JamListScreen> createState() => _JamListScreenState();
}

class _JamListScreenState extends State<JamListScreen> {
  final TrafficService _trafficService = TrafficService();
  final LocationService _locationService = LocationService();

  List<TrafficIncident> _jams = [];
  LatLng? _currentLocation;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchLocalJams();
  }

  Future<void> _fetchLocalJams() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final location = await _locationService.getCurrentLocation();
      if (location == null) {
        throw Exception(
            'Location not found. Ensure location services are enabled.');
      }

      _currentLocation = location;

      final bbox = GeoUtils.calculate15kmBoundingBox(location);
      final incidents = await _trafficService.fetchTrafficIncidents(bbox);

      // Calculate distances and sort
      incidents.sort((a, b) {
        final distA = GeoUtils.calculateDistance(location, a.location);
        final distB = GeoUtils.calculateDistance(location, b.location);
        return distA.compareTo(distB);
      });

      if (mounted) {
        setState(() {
          _jams = incidents;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Traffic Jams'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _trafficService.clearCache();
              _fetchLocalJams();
            },
          )
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _fetchLocalJams,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_jams.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline,
                size: 64, color: Colors.green[400]),
            const SizedBox(height: 16),
            const Text(
              'No heavy traffic around you!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: _jams.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final jam = _jams[index];
        final distance =
            GeoUtils.calculateDistance(_currentLocation!, jam.location);

        return Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSeverityIcon(jam),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            jam.streetName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                '${GeoUtils.formatDistance(distance)} away',
                                style: const TextStyle(
                                  color: Colors.blueGrey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _buildDelayBadge(jam.delayMinutes),
                  ],
                ),
                if (jam.description.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0, bottom: 4.0),
                    child: Divider(height: 1),
                  ),
                  Text(
                    jam.description,
                    style: TextStyle(color: Colors.grey[800], fontSize: 14),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Length: ${jam.lengthText}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      'Severity: ${_getSeverityText(jam)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _getSeverityColor(jam),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSeverityIcon(TrafficIncident incident) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _getSeverityColor(incident).withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        _getSeverityIcon(incident),
        color: _getSeverityColor(incident),
        size: 28,
      ),
    );
  }

  IconData _getSeverityIcon(TrafficIncident incident) {
    if (incident.magnitude >= 4 || incident.type == '8') return Icons.block;
    if (incident.magnitude == 3) return Icons.error;
    if (incident.magnitude == 2) return Icons.warning;
    return Icons.info;
  }

  Color _getSeverityColor(TrafficIncident incident) {
    if (incident.magnitude >= 4 || incident.type == '8') return Colors.black87;
    if (incident.magnitude == 3) return Colors.red[700]!;
    if (incident.magnitude == 2) return Colors.orange[700]!;
    return Colors.amber[700]!;
  }

  String _getSeverityText(TrafficIncident incident) {
    if (incident.magnitude >= 4 || incident.type == '8') {
      return 'CLOSED / SEVERE';
    }
    if (incident.magnitude == 3) {
      return 'MAJOR';
    }
    if (incident.magnitude == 2) {
      return 'MODERATE';
    }
    return 'MINOR';
  }

  Widget _buildDelayBadge(int delayMinutes) {
    if (delayMinutes <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.red[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        Formatters.formatDelay(delayMinutes),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.red[900],
        ),
      ),
    );
  }
}
