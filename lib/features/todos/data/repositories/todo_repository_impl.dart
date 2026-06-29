import 'dart:async';
import '../../../../core/database/local_storage.dart';
import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../datasources/todo_remote_data_source.dart';
import '../models/todo_model.dart';

class TodoRepositoryImpl implements TodoRepository {
  final TodoRemoteDataSource remoteDataSource;
  final LocalStorage localStorage;
  final NetworkInfo networkInfo;

  final StreamController<bool> _syncStateController = StreamController<bool>.broadcast();

  TodoRepositoryImpl({
    required this.remoteDataSource,
    required this.localStorage,
    required this.networkInfo,
  });

  @override
  Stream<bool> get syncStateStream => _syncStateController.stream;

  @override
  Future<Either<Failure, List<Todo>>> getTodos() async {
    try {
      List<TodoModel> todosList;
      if (await networkInfo.isConnected) {
        todosList = await remoteDataSource.getTodos();
        // Update local cache
        final jsonList = todosList.map((t) => t.toJson()).toList();
        await localStorage.cacheTodos(jsonList);
      } else {
        // Read cached list
        final cached = localStorage.getCachedTodos();
        todosList = cached.map((json) => TodoModel.fromJson(Map<String, dynamic>.from(json))).toList();
      }

      // Apply pending offline updates on top of the list so UI stays consistent
      final syncQueue = localStorage.getSyncQueue();
      final Map<String, Map<String, dynamic>> queueMap = {
        for (var action in syncQueue) action['todo_id'].toString(): action
      };

      final List<Todo> mergedList = todosList.map((todo) {
        if (queueMap.containsKey(todo.id)) {
          final isCompleted = queueMap[todo.id]!['is_completed'] as bool;
          return todo.copyWith(
            isCompleted: isCompleted,
            isPendingSync: true,
          );
        }
        return todo;
      }).toList();

      return Right(mergedList);
    } catch (e) {
      // Fallback to cache on error
      final cached = localStorage.getCachedTodos();
      if (cached.isNotEmpty) {
        final cachedList = cached.map((json) => TodoModel.fromJson(Map<String, dynamic>.from(json))).toList();
        return Right(cachedList);
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Todo>> toggleTodo({required String id, required bool isCompleted}) async {
    final updatedAt = DateTime.now().toUtc().toIso8601String();
    
    // Read from cache to update it immediately
    final cached = localStorage.getCachedTodos();
    final updatedCacheList = cached.map((json) {
      final map = Map<String, dynamic>.from(json);
      if (map['id']?.toString() == id || map['_id']?.toString() == id) {
        map['is_completed'] = isCompleted;
        map['updated_at'] = updatedAt;
      }
      return map;
    }).toList();
    await localStorage.cacheTodos(updatedCacheList);

    if (await networkInfo.isConnected) {
      try {
        final updatedTodo = await remoteDataSource.patchTodo(
          id: id,
          isCompleted: isCompleted,
          updatedAt: updatedAt,
        );
        return Right(updatedTodo);
      } catch (_) {
        // Fallback to queuing offline action if API call fails
      }
    }

    // Offline flow
    await localStorage.enqueueSyncAction(id, isCompleted, updatedAt);
    
    final offlineTodo = Todo(
      id: id,
      title: '', // Not strictly needed for toggling state representation
      description: '',
      isCompleted: isCompleted,
      updatedAt: updatedAt,
      dueAt: '',
      isPendingSync: true,
    );
    return Right(offlineTodo);
  }

  @override
  Future<Either<Failure, void>> syncPendingTodos() async {
    final queue = localStorage.getSyncQueue();
    if (queue.isEmpty) return const Right(null);

    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('Device is offline. Cannot sync.'));
    }

    try {
      _syncStateController.add(true); // Broadcasting syncing state
      await remoteDataSource.syncTodos(queue);
      await localStorage.clearSyncQueue();
      
      // Pull fresh data to make sure local cache matches server state
      final freshList = await remoteDataSource.getTodos();
      await localStorage.cacheTodos(freshList.map((t) => t.toJson()).toList());
      
      _syncStateController.add(false);
      return const Right(null);
    } catch (e) {
      _syncStateController.add(false);
      return Left(ServerFailure(e.toString()));
    }
  }
}
