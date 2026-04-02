import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../utils/geo_utils.dart';
import 'location_service.dart';
import 'traffic_service.dart';
import 'notification_service.dart';

class SpeedThresholds {
  static const double walking = 6.0;
  static const double driving = 20.0;
}

enum MovementState { stationary, walking, driving }

class DrivingMonitorService {
  static final DrivingMonitorService _instance =
      DrivingMonitorService._internal();
  factory DrivingMonitorService() => _instance;
  DrivingMonitorService._internal();

  final LocationService _locationService = LocationService();
  final TrafficService _trafficService = TrafficService();
  final NotificationService _notificationService = NotificationService();

  StreamSubscription<Position>? _positionStream;
  MovementState _currentState = MovementState.stationary;

  DateTime? _lastTrafficFetch;
  final Map<String, DateTime> _notifiedIncidents = {};

  bool _isMonitoring = false;

  Future<void> startMonitoring() async {
    if (_isMonitoring) return;

    final hasPerm = await _locationService.checkPermission();
    if (!hasPerm) return;

    await _notificationService.init();

    _isMonitoring = true;

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen(_onPositionUpdate);
  }

  void stopMonitoring() {
    _positionStream?.cancel();
    _isMonitoring = false;
    _currentState = MovementState.stationary;
  }

  Future<void> _onPositionUpdate(Position position) async {
    // position.speed is in m/s. Convert to km/h.
    final speedKmh = position.speed * 3.6;

    MovementState newState;
    if (speedKmh < SpeedThresholds.walking) {
      newState = MovementState.stationary;
    } else if (speedKmh < SpeedThresholds.driving) {
      newState = MovementState.walking;
    } else {
      newState = MovementState.driving;
    }

    final now = DateTime.now();

    if (newState == MovementState.driving) {
      if (_currentState != MovementState.driving) {
        debugPrint('Started driving. Checking for traffic...');
        await _checkTraffic(LatLng(position.latitude, position.longitude));
      } else {
        if (_lastTrafficFetch == null ||
            now.difference(_lastTrafficFetch!).inMinutes >= 10) {
          await _checkTraffic(LatLng(position.latitude, position.longitude));
        }
      }
    }

    _currentState = newState;
  }

  Future<void> _checkTraffic(LatLng currentPos) async {
    _lastTrafficFetch = DateTime.now();

    try {
      final bbox = GeoUtils.calculate15kmBoundingBox(currentPos);
      final incidents = await _trafficService.fetchTrafficIncidents(bbox);

      final severeJams = incidents
          .where((inc) =>
              inc.isHeavyTraffic &&
              GeoUtils.calculateDistance(currentPos, inc.location) <= 30.0)
          .toList();

      for (var jam in severeJams) {
        final now = DateTime.now();
        final lastNotified = _notifiedIncidents[jam.id];

        // Notify if not notified in the last 30 mins
        if (lastNotified == null ||
            now.difference(lastNotified).inMinutes > 30) {
          _notifiedIncidents[jam.id] = now;
          await _notificationService.showNotification(
            id: jam.id.hashCode,
            title: 'Traffic Alert: ${jam.streetName}',
            body: '${jam.delayMinutes} min delay ahead!',
          );
        }
      }
    } catch (e) {
      debugPrint('DrivingMonitorService checkTraffic error: $e');
    }
  }
}
