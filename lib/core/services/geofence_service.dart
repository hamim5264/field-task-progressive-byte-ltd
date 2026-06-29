import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../database/local_storage.dart';
import '../notifications/notification_manager.dart';

class GeofenceService {
  final LocalStorage localStorage;
  final NotificationManager notificationManager;
  
  // Set to keep track of currently active/breached geofence IDs
  final Set<String> _activeGeofences = {};
  
  StreamSubscription<Position>? _positionSubscription;

  GeofenceService({required this.localStorage, required this.notificationManager});

  Future<void> startMonitoring() async {
    // Request permissions
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    // Start location updates listener
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Check updates every 10 meters
    );

    _positionSubscription = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position position) {
      _evaluateGeofences(position);
    });
  }

  void stopMonitoring() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  void _evaluateGeofences(Position position) {
    // Read the list of locations cached on the device
    final cachedData = localStorage.getCachedLocations();
    if (cachedData.isEmpty) return;

    for (var locationMap in cachedData) {
      final String? id = locationMap['id']?.toString() ?? locationMap['_id']?.toString();
      final String name = locationMap['location_name'] ?? 'Saved Location';
      final double? lat = double.tryParse(locationMap['latitude']?.toString() ?? '');
      final double? lng = double.tryParse(locationMap['longitude']?.toString() ?? '');
      final double radius = double.tryParse(locationMap['radius_m']?.toString() ?? '') ?? 100.0;
      final bool isActive = locationMap['is_active'] ?? true;

      if (id == null || lat == null || lng == null || !isActive) continue;

      final double distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        lat,
        lng,
      );

      if (distance <= radius) {
        // User is inside the geofence
        if (!_activeGeofences.contains(id)) {
          _activeGeofences.add(id);
          // Trigger local notification
          notificationManager.showNotification(
            id: id.hashCode,
            title: 'Geofence Entered',
            body: 'You entered $name',
          );
        }
      } else {
        // User is outside the geofence
        if (_activeGeofences.contains(id)) {
          _activeGeofences.remove(id);
        }
      }
    }
  }
}
