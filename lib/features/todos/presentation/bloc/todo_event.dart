abstract class TodoEvent {
  const TodoEvent();
}

class LoadTodosEvent extends TodoEvent {}

class ToggleTodoEvent extends TodoEvent {
  final String id;
  final bool isCompleted;

  const ToggleTodoEvent({required this.id, required this.isCompleted});
}

class SyncPendingTodosEvent extends TodoEvent {}

class ConnectivityChangedEvent extends TodoEvent {
  final bool isConnected;

  const ConnectivityChangedEvent(this.isConnected);
}

class SyncStateChangedEvent extends TodoEvent {
  final bool isSyncing;

  const SyncStateChangedEvent(this.isSyncing);
}
