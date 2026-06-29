import 'package:dio/dio.dart';
import '../database/local_storage.dart';

class ApiClient {
  final Dio dio;
  final LocalStorage localStorage;
  static const String baseUrl = 'https://todo.progressivebyte.com';
  // Wait, let's make it configurable or fallback, but default to localhost:5858 (or 10.0.2.2:5858 for android emulator).
  // Let's dynamically detect if the platform is Android to choose between 10.0.2.2 and localhost.
  
  ApiClient(this.dio, this.localStorage) {
    dio.options.baseUrl = baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 10);
    dio.options.receiveTimeout = const Duration(seconds: 10);

    // Request & Authorization Interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Do not add Authorization token for register/login/refresh
          if (!options.path.contains('/auth/register') &&
              !options.path.contains('/auth/login') &&
              !options.path.contains('/auth/refresh')) {
            final token = await localStorage.getAccessToken();
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // If we receive a 401 Unauthorized, try to refresh the token
          if (error.response?.statusCode == 401 && 
              !error.requestOptions.path.contains('/auth/register') &&
              !error.requestOptions.path.contains('/auth/login') &&
              !error.requestOptions.path.contains('/auth/refresh')) {
            
            final success = await _refreshToken();
            if (success) {
              // Retry the original request
              final options = error.requestOptions;
              final token = await localStorage.getAccessToken();
              options.headers['Authorization'] = 'Bearer $token';
              
              try {
                final response = await dio.fetch(options);
                return handler.resolve(response);
              } on DioException catch (e) {
                return handler.next(e);
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<bool> _refreshToken() async {
    final refreshToken = await localStorage.getRefreshToken();
    if (refreshToken == null) return false;

    try {
      // Create a clean Dio instance to avoid recursive intercepts
      final refreshDio = Dio(BaseOptions(baseUrl: baseUrl));
      final response = await refreshDio.post(
        '/api/v1/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        final newAccessToken = data['access_token'] ?? data['data']['access_token'];
        final newRefreshToken = data['refresh_token'] ?? data['data']['refresh_token'] ?? refreshToken;
        
        await localStorage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );
        return true;
      }
    } catch (_) {
      // Refresh token is expired or invalid, clear everything
      await localStorage.clearTokens();
      await localStorage.clearUserProfile();
    }
    return false;
  }
}
