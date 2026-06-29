import '../../../../core/errors/either.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/todo_repository.dart';

class SyncPendingTodosUseCase {
  final TodoRepository repository;

  SyncPendingTodosUseCase(this.repository);

  Future<Either<Failure, void>> call() {
    return repository.syncPendingTodos();
  }
}
