import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../database/local_storage.dart';
import '../notifications/notification_manager.dart';

class GeofenceService {
  final LocalStorage localStorage;
  final NotificationManager notificationManager;

  final Set<String> _activeGeofences = {};

  StreamSubscription<Position>? _positionSubscription;

  GeofenceService({
    required this.localStorage,
    required this.notificationManager,
  });

  Future<void> startMonitoring() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            evaluateGeofences(position);
          },
        );
  }

  void stopMonitoring() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  void evaluateGeofences(Position position) {
    final cachedData = localStorage.getCachedLocations();
    if (cachedData.isEmpty) return;

    for (var locationMap in cachedData) {
      final String? id =
          locationMap['id']?.toString() ?? locationMap['_id']?.toString();
      final String name = locationMap['location_name'] ?? 'Saved Location';
      final double? lat = double.tryParse(
        locationMap['latitude']?.toString() ?? '',
      );
      final double? lng = double.tryParse(
        locationMap['longitude']?.toString() ?? '',
      );
      final double radius =
          double.tryParse(locationMap['radius_m']?.toString() ?? '') ?? 100.0;
      final bool isActive = locationMap['is_active'] ?? true;

      if (id == null || lat == null || lng == null || !isActive) continue;

      final double distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        lat,
        lng,
      );

      if (distance <= radius) {
        if (!_activeGeofences.contains(id)) {
          _activeGeofences.add(id);

          localStorage.cacheNotification({
            'id': '${id}_${DateTime.now().millisecondsSinceEpoch}',
            'title': 'Geofence Entered',
            'body': 'You entered $name',
            'timestamp': DateTime.now().toIso8601String(),
          });

          notificationManager.showNotification(
            id: id.hashCode,
            title: 'Geofence Entered',
            body: 'You entered $name',
          );
        }
      } else {
        if (_activeGeofences.contains(id)) {
          _activeGeofences.remove(id);
        }
      }
    }
  }
}
