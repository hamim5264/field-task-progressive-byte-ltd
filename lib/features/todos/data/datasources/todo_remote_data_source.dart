import 'package:dio/dio.dart';
import '../../../../core/api/api_client.dart';
import '../models/todo_model.dart';

abstract class TodoRemoteDataSource {
  Future<List<TodoModel>> getTodos();

  Future<TodoModel> patchTodo({
    required String id,
    required bool isCompleted,
    required String updatedAt,
  });

  Future<void> syncTodos(List<Map<String, dynamic>> changes);
}

class TodoRemoteDataSourceImpl implements TodoRemoteDataSource {
  final ApiClient apiClient;

  TodoRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<TodoModel>> getTodos() async {
    try {
      final response = await apiClient.dio.get('/api/v1/todos');
      final List<dynamic> data = response.data['data'] ?? response.data;
      return data.map((json) => TodoModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to load todos.',
      );
    }
  }

  @override
  Future<TodoModel> patchTodo({
    required String id,
    required bool isCompleted,
    required String updatedAt,
  }) async {
    try {
      final response = await apiClient.dio.patch(
        '/api/v1/todos/$id',
        data: {'is_completed': isCompleted, 'updated_at': updatedAt},
      );
      final dynamic data = response.data['data'] ?? response.data;
      return TodoModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to update todo.',
      );
    }
  }

  @override
  Future<void> syncTodos(List<Map<String, dynamic>> changes) async {
    try {
      await apiClient.dio.post(
        '/api/v1/todos/sync',
        data: {'changes': changes},
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.response?.data?['error'] ??
            'Failed to sync offline changes.',
      );
    }
  }
}
