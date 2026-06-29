import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/database/local_storage.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/get_todos_use_case.dart';
import '../../domain/usecases/sync_pending_todos_use_case.dart';
import '../../domain/usecases/toggle_todo_use_case.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final GetTodosUseCase getTodosUseCase;
  final ToggleTodoUseCase toggleTodoUseCase;
  final SyncPendingTodosUseCase syncPendingTodosUseCase;
  final TodoRepository repository;
  final NetworkInfo networkInfo;
  final LocalStorage localStorage;

  StreamSubscription? _connectivitySubscription;
  StreamSubscription? _syncStateSubscription;

  TodoBloc({
    required this.getTodosUseCase,
    required this.toggleTodoUseCase,
    required this.syncPendingTodosUseCase,
    required this.repository,
    required this.networkInfo,
    required this.localStorage,
  }) : super(TodoInitialState()) {
    on<LoadTodosEvent>(_onLoadTodos);
    on<ToggleTodoEvent>(_onToggleTodo);
    on<SyncPendingTodosEvent>(_onSyncPendingTodos);
    on<ConnectivityChangedEvent>(_onConnectivityChanged);
    on<SyncStateChangedEvent>(_onSyncStateChanged);

    // Listen to network changes
    _connectivitySubscription = networkInfo.onConnectivityChanged.listen((_) {
      networkInfo.isConnected.then((connected) {
        add(ConnectivityChangedEvent(connected));
      });
    });

    // Listen to repository sync status broadcasts
    _syncStateSubscription = repository.syncStateStream.listen((isSyncing) {
      add(SyncStateChangedEvent(isSyncing));
    });
  }

  void _onSyncStateChanged(SyncStateChangedEvent event, Emitter<TodoState> emit) {
    if (state is TodosLoadedState) {
      final currentState = state as TodosLoadedState;
      emit(currentState.copyWith(
        isSyncing: event.isSyncing,
        pendingCount: localStorage.getSyncQueue().length,
      ));
    }
  }

  Future<void> _onLoadTodos(LoadTodosEvent event, Emitter<TodoState> emit) async {
    emit(TodoLoadingState());
    final isConnected = await networkInfo.isConnected;
    final result = await getTodosUseCase();

    result.fold(
      (failure) => emit(TodoErrorState(failure.message)),
      (todos) {
        emit(TodosLoadedState(
          todos: todos,
          isOffline: !isConnected,
          pendingCount: localStorage.getSyncQueue().length,
        ));
      },
    );
  }

  Future<void> _onToggleTodo(ToggleTodoEvent event, Emitter<TodoState> emit) async {
    final currentState = state;
    if (currentState is TodosLoadedState) {
      // Optimistically update UI checklist checkmarks immediately
      final updatedTodos = currentState.todos.map((t) {
        if (t.id == event.id) {
          return t.copyWith(
            isCompleted: event.isCompleted,
            isPendingSync: true, // Marked pending until sync finishes
          );
        }
        return t;
      }).toList();

      emit(currentState.copyWith(
        todos: updatedTodos,
        pendingCount: localStorage.getSyncQueue().length + 1,
      ));

      final result = await toggleTodoUseCase(id: event.id, isCompleted: event.isCompleted);
      
      result.fold(
        (failure) => emit(TodoErrorState(failure.message)),
        (_) {
          // Re-load list to resolve values & states cleanly
          add(LoadTodosEvent());
        },
      );
    }
  }

  Future<void> _onSyncPendingTodos(SyncPendingTodosEvent event, Emitter<TodoState> emit) async {
    final result = await syncPendingTodosUseCase();
    result.fold(
      (failure) => emit(TodoErrorState(failure.message)),
      (_) {
        add(LoadTodosEvent());
      },
    );
  }

  Future<void> _onConnectivityChanged(ConnectivityChangedEvent event, Emitter<TodoState> emit) async {
    if (event.isConnected) {
      // Reconnected! Automatically trigger sync
      add(SyncPendingTodosEvent());
    } else {
      // Offline! Update status bar indicator
      if (state is TodosLoadedState) {
        final currentState = state as TodosLoadedState;
        emit(currentState.copyWith(isOffline: true));
      }
    }
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    _syncStateSubscription?.cancel();
    return super.close();
  }
}
