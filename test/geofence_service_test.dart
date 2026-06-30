import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:field_track/core/services/geofence_service.dart';
import 'package:field_track/core/database/local_storage.dart';
import 'package:field_track/core/notifications/notification_manager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class MockLocalStorage extends LocalStorage {
  final List<Map<String, dynamic>> _mockLocations;
  final List<Map<String, dynamic>> cachedNotificationsList = [];

  MockLocalStorage(this._mockLocations) : super(const FlutterSecureStorage());

  @override
  List<dynamic> getCachedLocations() {
    return _mockLocations;
  }

  @override
  Future<void> cacheNotification(Map<String, dynamic> notification) async {
    cachedNotificationsList.add(notification);
  }
}

class MockNotificationManager extends NotificationManager {
  final List<Map<String, dynamic>> triggeredNotifications = [];

  MockNotificationManager() : super(FlutterLocalNotificationsPlugin());

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    triggeredNotifications.add({'id': id, 'title': title, 'body': body});
  }
}

void main() {
  group('GeofenceService Evaluation Tests', () {
    late MockNotificationManager mockNotificationManager;
    late MockLocalStorage mockLocalStorage;
    late GeofenceService geofenceService;

    final mockLocations = [
      {
        'id': 'loc_1',
        'location_name': 'Downtown Branch',
        'latitude': 25.2048,
        'longitude': 55.2708,
        'radius_m': 150.0,
        'is_active': true,
      },
      {
        'id': 'loc_2',
        'location_name': 'Inactive Depot',
        'latitude': 25.2100,
        'longitude': 55.2800,
        'radius_m': 100.0,
        'is_active': false,
      },
    ];

    setUp(() {
      mockNotificationManager = MockNotificationManager();
      mockLocalStorage = MockLocalStorage(mockLocations);
      geofenceService = GeofenceService(
        localStorage: mockLocalStorage,
        notificationManager: mockNotificationManager,
      );
    });

    test('should trigger notification when entering active geofence area', () {
      final insidePosition = Position(
        latitude: 25.2045,
        longitude: 55.2705,
        timestamp: DateTime.now(),
        accuracy: 5.0,
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      );

      geofenceService.evaluateGeofences(insidePosition);

      expect(mockNotificationManager.triggeredNotifications.length, 1);
      expect(
        mockNotificationManager.triggeredNotifications.first['title'],
        'Geofence Entered',
      );
      expect(
        mockNotificationManager.triggeredNotifications.first['body'],
        'You entered Downtown Branch',
      );
    });

    test(
      'should persist notification to local storage cache on geofence entry',
      () {
        final insidePosition = Position(
          latitude: 25.2045,
          longitude: 55.2705,
          timestamp: DateTime.now(),
          accuracy: 5.0,
          altitude: 0.0,
          heading: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
          altitudeAccuracy: 0.0,
          headingAccuracy: 0.0,
        );

        geofenceService.evaluateGeofences(insidePosition);

        expect(mockLocalStorage.cachedNotificationsList.length, 1);
        expect(
          mockLocalStorage.cachedNotificationsList.first['title'],
          'Geofence Entered',
        );
        expect(
          mockLocalStorage.cachedNotificationsList.first['body'],
          'You entered Downtown Branch',
        );
      },
    );

    test(
      'should not trigger notification repeatedly for the same geofence',
      () {
        final insidePosition = Position(
          latitude: 25.2045,
          longitude: 55.2705,
          timestamp: DateTime.now(),
          accuracy: 5.0,
          altitude: 0.0,
          heading: 0.0,
          speed: 0.0,
          speedAccuracy: 0.0,
          altitudeAccuracy: 0.0,
          headingAccuracy: 0.0,
        );

        geofenceService.evaluateGeofences(insidePosition);
        geofenceService.evaluateGeofences(insidePosition);

        expect(mockNotificationManager.triggeredNotifications.length, 1);
      },
    );

    test('should reset active geofence state when exiting area', () {
      final insidePosition = Position(
        latitude: 25.2045,
        longitude: 55.2705,
        timestamp: DateTime.now(),
        accuracy: 5.0,
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      );

      final outsidePosition = Position(
        latitude: 26.0000,
        longitude: 56.0000,
        timestamp: DateTime.now(),
        accuracy: 5.0,
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      );

      geofenceService.evaluateGeofences(insidePosition);
      geofenceService.evaluateGeofences(outsidePosition);
      geofenceService.evaluateGeofences(insidePosition);

      expect(mockNotificationManager.triggeredNotifications.length, 2);
    });

    test('should not trigger notification for inactive geofences', () {
      final insidePosition = Position(
        latitude: 25.2101,
        longitude: 55.2801,
        timestamp: DateTime.now(),
        accuracy: 5.0,
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      );

      geofenceService.evaluateGeofences(insidePosition);

      expect(mockNotificationManager.triggeredNotifications.isEmpty, true);
    });
  });
}
