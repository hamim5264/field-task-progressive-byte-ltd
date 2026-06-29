import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/database/local_storage.dart';
import 'core/notifications/notification_manager.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/screens/dashboard_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/locations/presentation/bloc/location_bloc.dart';
import 'features/locations/presentation/screens/add_edit_location_screen.dart';
import 'features/todos/presentation/bloc/todo_bloc.dart';
import 'get_it_setup.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependency locator configurations
  await setupDependencyInjection();
  
  // Initialize database caching
  await LocalStorage.init();
  
  // Initialize local notifications
  await getIt<NotificationManager>().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => getIt<AuthBloc>()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<LocationBloc>(
          create: (context) => getIt<LocationBloc>(),
        ),
        BlocProvider<TodoBloc>(
          create: (context) => getIt<TodoBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'FieldTrack',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system, // Dynamically follow phone's dark mode
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/add-edit-location': (context) => const AddEditLocationScreen(),
        },
      ),
    );
  }
}
