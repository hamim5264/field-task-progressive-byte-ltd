import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../entities/todo.dart';
import '../repositories/todo_repository.dart';

class ToggleTodoUseCase {
  final TodoRepository repository;

  ToggleTodoUseCase(this.repository);

  Future<Either<Failure, Todo>> call({
    required String id,
    required bool isCompleted,
  }) {
    return repository.toggleTodo(id: id, isCompleted: isCompleted);
  }
}
