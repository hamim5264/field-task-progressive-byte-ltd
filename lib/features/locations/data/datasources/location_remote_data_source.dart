import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../models/location_model.dart';

abstract class LocationRemoteDataSource {
  Future<List<LocationModel>> getLocations();

  Future<LocationModel> addLocation({
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
  });

  Future<LocationModel> updateLocation({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  });

  Future<void> deleteLocation(String id);
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final ApiClient apiClient;

  LocationRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<LocationModel>> getLocations() async {
    try {
      final response = await apiClient.dio.get('/api/v1/locations');
      final List<dynamic> data = response.data['data'] ?? response.data;
      return data.map((json) => LocationModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to load locations.',
      );
    }
  }

  @override
  Future<LocationModel> addLocation({
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
  }) async {
    try {
      final response = await apiClient.dio.post(
        '/api/v1/locations',
        data: {
          'location_name': name,
          'latitude': latitude,
          'longitude': longitude,
          'radius_m': radiusM,
        },
      );
      final dynamic data = response.data['data'] ?? response.data;
      return LocationModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to add location.',
      );
    }
  }

  @override
  Future<LocationModel> updateLocation({
    required String id,
    required String name,
    required double latitude,
    required double longitude,
    required double radiusM,
    required bool isActive,
  }) async {
    try {
      final response = await apiClient.dio.put(
        '/api/v1/locations/$id',
        data: {
          'location_name': name,
          'latitude': latitude,
          'longitude': longitude,
          'radius_m': radiusM,
          'is_active': isActive,
        },
      );
      final dynamic data = response.data['data'] ?? response.data;
      return LocationModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to update location.',
      );
    }
  }

  @override
  Future<void> deleteLocation(String id) async {
    try {
      await apiClient.dio.delete('/api/v1/locations/$id');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to delete location.',
      );
    }
  }
}
