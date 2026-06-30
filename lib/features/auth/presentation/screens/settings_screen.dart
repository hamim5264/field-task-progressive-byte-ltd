import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_mode_notifier.dart';
import '../../../../core/database/local_storage.dart';
import '../../../../get_it_setup.dart';
import '../widgets/notification_preference_tile.dart';
import '../widgets/theme_selection_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storage = getIt<LocalStorage>();
  final _themeNotifier = getIt<ThemeModeNotifier>();

  late bool _notificationsEnabled;
  late String _selectedThemeMode;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = _storage.isNotificationsEnabled();
    _selectedThemeMode = _storage.getThemeMode();
  }

  void _onNotificationsToggled(bool value) async {
    await _storage.setNotificationsEnabled(value);
    setState(() {
      _notificationsEnabled = value;
    });
  }

  void _onThemeModeChanged(String value) async {
    await _themeNotifier.updateThemeMode(value);
    setState(() {
      _selectedThemeMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.dark : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.2 : 0.04,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.chevron_left,
                      color: isDark ? Colors.white : AppColors.lightText,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            Text(
              'Preferences',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 12),
            NotificationPreferenceTile(
              value: _notificationsEnabled,
              onChanged: _onNotificationsToggled,
              isDark: isDark,
            ),
            const SizedBox(height: 32),

            Text(
              'Appearance',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 12),
            ThemeSelectionCard(
              selectedThemeMode: _selectedThemeMode,
              onThemeModeChanged: _onThemeModeChanged,
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }
}
