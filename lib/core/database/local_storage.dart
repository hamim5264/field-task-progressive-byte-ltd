import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class LocalStorage {
  final FlutterSecureStorage _secureStorage;
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  LocalStorage(this._secureStorage);

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox('settings');
    await Hive.openBox('todos_cache');
    await Hive.openBox('todos_sync_queue');
    await Hive.openBox('locations_cache');
    await Hive.openBox('notifications_history');
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _secureStorage.write(key: _accessTokenKey, value: accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
  }

  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  Future<void> clearTokens() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
  }

  Box get _settingsBox => Hive.box('settings');

  Future<void> saveUserProfile(Map<String, dynamic> userJson) async {
    await _settingsBox.put('user_profile', userJson);
  }

  Map<String, dynamic>? getUserProfile() {
    final data = _settingsBox.get('user_profile');
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  Future<void> clearUserProfile() async {
    await _settingsBox.delete('user_profile');
  }

  bool isNotificationsEnabled() {
    return _settingsBox.get('notifications_enabled', defaultValue: true)
        as bool;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _settingsBox.put('notifications_enabled', enabled);
  }

  Box get _todosCacheBox => Hive.box('todos_cache');

  Future<void> cacheTodos(List<dynamic> todosJsonList) async {
    await _todosCacheBox.put('list', todosJsonList);
  }

  List<dynamic> getCachedTodos() {
    return _todosCacheBox.get('list', defaultValue: []) as List<dynamic>;
  }

  Box get _todosSyncQueueBox => Hive.box('todos_sync_queue');

  Future<void> enqueueSyncAction(
    String todoId,
    bool isCompleted,
    String updatedAt,
  ) async {
    await _todosSyncQueueBox.put(todoId, {
      'todo_id': todoId,
      'is_completed': isCompleted,
      'updated_at': updatedAt,
    });
  }

  List<Map<String, dynamic>> getSyncQueue() {
    final List<Map<String, dynamic>> list = [];
    for (var key in _todosSyncQueueBox.keys) {
      final value = _todosSyncQueueBox.get(key);
      if (value != null) {
        list.add(Map<String, dynamic>.from(value));
      }
    }
    return list;
  }

  Future<void> clearSyncQueue() async {
    await _todosSyncQueueBox.clear();
  }

  Future<void> removeFromSyncQueue(String todoId) async {
    await _todosSyncQueueBox.delete(todoId);
  }

  Box get _locationsCacheBox => Hive.box('locations_cache');

  Future<void> cacheLocations(List<dynamic> locationsJsonList) async {
    await _locationsCacheBox.put('list', locationsJsonList);
  }

  List<dynamic> getCachedLocations() {
    return _locationsCacheBox.get('list', defaultValue: []) as List<dynamic>;
  }

  Future<void> clearTodosCache() async {
    await _todosCacheBox.clear();
  }

  Future<void> clearLocationsCache() async {
    await _locationsCacheBox.clear();
  }

  String getThemeMode() {
    return _settingsBox.get('theme_mode', defaultValue: 'system') as String;
  }

  Future<void> setThemeMode(String mode) async {
    await _settingsBox.put('theme_mode', mode);
  }

  Box get _notificationsHistoryBox => Hive.box('notifications_history');

  Future<void> cacheNotification(Map<String, dynamic> notification) async {
    final list = getNotifications();
    list.insert(0, notification);
    await _notificationsHistoryBox.put('list', list);
  }

  List<dynamic> getNotifications() {
    return _notificationsHistoryBox.get('list', defaultValue: [])
        as List<dynamic>;
  }

  Future<void> clearNotifications() async {
    await _notificationsHistoryBox.clear();
  }
}
