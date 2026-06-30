import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'core/api/api_client.dart';
import 'core/database/local_storage.dart';
import 'core/network/network_info.dart';
import 'core/notifications/notification_manager.dart';
import 'core/services/geofence_service.dart';
import 'core/theme/theme_mode_notifier.dart';

// Features - Auth
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/get_current_user_use_case.dart';
import 'features/auth/domain/usecases/login_use_case.dart';
import 'features/auth/domain/usecases/logout_use_case.dart';
import 'features/auth/domain/usecases/register_use_case.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// Features - Locations
import 'features/locations/data/datasources/location_remote_data_source.dart';
import 'features/locations/data/repositories/location_repository_impl.dart';
import 'features/locations/domain/repositories/location_repository.dart';
import 'features/locations/domain/usecases/add_location_use_case.dart';
import 'features/locations/domain/usecases/delete_location_use_case.dart';
import 'features/locations/domain/usecases/get_locations_use_case.dart';
import 'features/locations/domain/usecases/update_location_use_case.dart';
import 'features/locations/presentation/bloc/location_bloc.dart';

// Features - Todos
import 'features/todos/data/datasources/todo_remote_data_source.dart';
import 'features/todos/data/repositories/todo_repository_impl.dart';
import 'features/todos/domain/repositories/todo_repository.dart';
import 'features/todos/domain/usecases/get_todos_use_case.dart';
import 'features/todos/domain/usecases/sync_pending_todos_use_case.dart';
import 'features/todos/domain/usecases/toggle_todo_use_case.dart';
import 'features/todos/presentation/bloc/todo_bloc.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // External Dependencies
  getIt.registerLazySingleton<Dio>(() => Dio());
  getIt.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  getIt.registerLazySingleton<FlutterLocalNotificationsPlugin>(
    () => FlutterLocalNotificationsPlugin(),
  );
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());

  // Core Services
  getIt.registerLazySingleton<LocalStorage>(() => LocalStorage(getIt()));
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt()));
  getIt.registerLazySingleton<NotificationManager>(
    () => NotificationManager(getIt()),
  );
  getIt.registerLazySingleton<ApiClient>(() => ApiClient(getIt(), getIt()));
  getIt.registerLazySingleton<ThemeModeNotifier>(
    () => ThemeModeNotifier(getIt()),
  );
  getIt.registerLazySingleton<GeofenceService>(
    () => GeofenceService(localStorage: getIt(), notificationManager: getIt()),
  );

  // Feature: Auth
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt(),
      localStorage: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton(() => LoginUseCase(getIt()));
  getIt.registerLazySingleton(() => RegisterUseCase(getIt()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt()));
  getIt.registerLazySingleton(() => GetCurrentUserUseCase(getIt()));
  getIt.registerFactory(
    () => AuthBloc(
      loginUseCase: getIt(),
      registerUseCase: getIt(),
      logoutUseCase: getIt(),
      getCurrentUserUseCase: getIt(),
    ),
  );

  // Feature: Locations
  getIt.registerLazySingleton<LocationRemoteDataSource>(
    () => LocationRemoteDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(
      remoteDataSource: getIt(),
      localStorage: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton(() => GetLocationsUseCase(getIt()));
  getIt.registerLazySingleton(() => AddLocationUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdateLocationUseCase(getIt()));
  getIt.registerLazySingleton(() => DeleteLocationUseCase(getIt()));
  getIt.registerFactory(
    () => LocationBloc(
      getLocationsUseCase: getIt(),
      addLocationUseCase: getIt(),
      updateLocationUseCase: getIt(),
      deleteLocationUseCase: getIt(),
    ),
  );

  // Feature: Todos
  getIt.registerLazySingleton<TodoRemoteDataSource>(
    () => TodoRemoteDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(
      remoteDataSource: getIt(),
      localStorage: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton(() => GetTodosUseCase(getIt()));
  getIt.registerLazySingleton(() => ToggleTodoUseCase(getIt()));
  getIt.registerLazySingleton(() => SyncPendingTodosUseCase(getIt()));
  getIt.registerFactory(
    () => TodoBloc(
      getTodosUseCase: getIt(),
      toggleTodoUseCase: getIt(),
      syncPendingTodosUseCase: getIt(),
      repository: getIt(),
      networkInfo: getIt(),
      localStorage: getIt(),
    ),
  );
}
