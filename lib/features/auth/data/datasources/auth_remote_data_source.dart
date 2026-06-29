import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login({required String email, required String password});
  Future<UserModel> register({required String email, required String password, required String fullName});
  Future<UserModel> getCurrentUser();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<Map<String, dynamic>> login({required String email, required String password}) async {
    try {
      final response = await apiClient.dio.post(
        '/api/v1/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data;
      // Depending on API response shape, extract accessToken & refreshToken
      final payload = data['data'] ?? data;
      return payload;
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? e.response?.data?['error'] ?? 'Login failed. Please check credentials.');
    }
  }

  @override
  Future<UserModel> register({required String email, required String password, required String fullName}) async {
    try {
      final response = await apiClient.dio.post(
        '/api/v1/auth/register',
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
        },
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? e.response?.data?['error'] ?? 'Registration failed.');
    }
  }

  @override
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await apiClient.dio.get('/api/v1/me');
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? e.response?.data?['error'] ?? 'Failed to get user profile.');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.dio.post('/api/v1/auth/logout');
    } catch (_) {
      // Even if network call fails, we proceed with local logout.
    }
  }
}
