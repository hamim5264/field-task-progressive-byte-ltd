import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/database/local_storage.dart';
import 'core/notifications/notification_manager.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_notifier.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/screens/dashboard_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/settings_screen.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/locations/presentation/bloc/location_bloc.dart';
import 'features/locations/presentation/screens/add_edit_location_screen.dart';
import 'features/locations/presentation/screens/notifications_screen.dart';
import 'features/todos/presentation/bloc/todo_bloc.dart';
import 'get_it_setup.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupDependencyInjection();

  await LocalStorage.init();

  await getIt<NotificationManager>().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = getIt<ThemeModeNotifier>();

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => getIt<AuthBloc>()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<LocationBloc>(create: (context) => getIt<LocationBloc>()),
        BlocProvider<TodoBloc>(create: (context) => getIt<TodoBloc>()),
      ],
      child: ListenableBuilder(
        listenable: themeNotifier,
        builder: (context, _) {
          return MaterialApp(
            navigatorKey: NotificationManager.navigatorKey,
            title: 'FieldTrack',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeNotifier.themeMode,
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/dashboard': (context) => const DashboardScreen(),
              '/add-edit-location': (context) => const AddEditLocationScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/notifications': (context) => const NotificationsScreen(),
            },
          );
        },
      ),
    );
  }
}
