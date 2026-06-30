import '../../domain/entities/todo.dart';

abstract class TodoState {
  const TodoState();
}

class TodoInitialState extends TodoState {}

class TodoLoadingState extends TodoState {}

class TodosLoadedState extends TodoState {
  final List<Todo> todos;
  final bool isOffline;
  final bool isSyncing;
  final int pendingCount;

  const TodosLoadedState({
    required this.todos,
    required this.isOffline,
    this.isSyncing = false,
    this.pendingCount = 0,
  });

  TodosLoadedState copyWith({
    List<Todo>? todos,
    bool? isOffline,
    bool? isSyncing,
    int? pendingCount,
  }) {
    return TodosLoadedState(
      todos: todos ?? this.todos,
      isOffline: isOffline ?? this.isOffline,
      isSyncing: isSyncing ?? this.isSyncing,
      pendingCount: pendingCount ?? this.pendingCount,
    );
  }
}

class TodoErrorState extends TodoState {
  final String message;

  const TodoErrorState(this.message);
}
