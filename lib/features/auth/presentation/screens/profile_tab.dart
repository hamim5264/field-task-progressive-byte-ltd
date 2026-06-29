import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/database/local_storage.dart';
import '../../../../get_it_setup.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_stat_card.dart';
import '../widgets/profile_menu_card.dart';
import '../widgets/help_support_dialog.dart';
import '../../../todos/presentation/bloc/todo_bloc.dart';
import '../../../todos/presentation/bloc/todo_state.dart';
import '../../../todos/presentation/bloc/todo_event.dart';
import '../../../locations/presentation/bloc/location_bloc.dart';
import '../../../locations/presentation/bloc/location_state.dart';
import '../../../locations/presentation/bloc/location_event.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  int _locationsCount = 0;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    final storage = getIt<LocalStorage>();
    final cached = storage.getCachedLocations();
    setState(() {
      _locationsCount = cached.where((l) {
        if (l is Map) {
          return l['is_active'] == true || l['isActive'] == true;
        }
        return false;
      }).length;
      _notificationsEnabled = storage.isNotificationsEnabled();
    });
  }

  void _showFeatureUnavailable(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature is not implemented yet'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF475569),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showHelpSupportDialog() {
    showDialog(
      context: context,
      builder: (context) => const HelpSupportDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Fetch dynamic task stats
    final todoBloc = context.watch<TodoBloc>();
    int completedCount = 0;
    int totalCount = 0;
    if (todoBloc.state is TodosLoadedState) {
      final todos = (todoBloc.state as TodosLoadedState).todos;
      totalCount = todos.length;
      completedCount = todos.where((t) => t.isCompleted).length;
    }

    // Fetch dynamic location stats
    final locationBloc = context.watch<LocationBloc>();
    int activeLocationsCount = 0;
    if (locationBloc.state is LocationsLoadedState) {
      activeLocationsCount = (locationBloc.state as LocationsLoadedState).locations.where((l) => l.isActive).length;
    } else {
      activeLocationsCount = _locationsCount;
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : const Color(0xFFF8FAFC),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          String name = 'John Doe';
          String email = 'john.doe@example.com';
          String role = 'field_user';

          if (state is AuthenticatedState) {
            name = state.user.fullName;
            email = state.user.email;
            role = state.user.role;
          }

          return SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                _loadStats();
                context.read<TodoBloc>().add(LoadTodosEvent());
                context.read<LocationBloc>().add(LoadLocationsEvent());
              },
              color: AppColors.theme,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Inter',
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // User Info Card
                    ProfileHeaderCard(
                      name: name,
                      email: email,
                      role: role,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    // Stats Row
                    Row(
                      children: [
                        Expanded(
                          child: ProfileStatCard(
                            value: '$completedCount/$totalCount',
                            title: 'Tasks done today',
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ProfileStatCard(
                            value: '$activeLocationsCount',
                            title: 'Active locations',
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Menu Options Card
                    ProfileMenuCard(
                      notificationsEnabled: _notificationsEnabled,
                      onNotificationsChanged: (val) async {
                        final storage = getIt<LocalStorage>();
                        await storage.setNotificationsEnabled(val);
                        setState(() {
                          _notificationsEnabled = val;
                        });
                      },
                      onEditProfileTap: () => _showFeatureUnavailable('Edit profile'),
                      onSettingsTap: () => _showFeatureUnavailable('Settings'),
                      onHelpSupportTap: _showHelpSupportDialog,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 32),

                    // Sign Out Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          context.read<AuthBloc>().add(LogoutRequestedEvent());
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Color(0xFFEF4444), width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          backgroundColor: Colors.transparent,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.logout_rounded,
                              color: Color(0xFFEF4444),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Sign out',
                              style: TextStyle(
                                color: const Color(0xFFEF4444),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
