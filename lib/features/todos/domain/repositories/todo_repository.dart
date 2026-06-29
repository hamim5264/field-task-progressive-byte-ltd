import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/todo.dart';

abstract class TodoRepository {
  Future<Either<Failure, List<Todo>>> getTodos();
  Future<Either<Failure, Todo>> toggleTodo({required String id, required bool isCompleted});
  Future<Either<Failure, void>> syncPendingTodos();
  Stream<bool> get syncStateStream; // Stream to emit true when sync starts/ends or changes
}
