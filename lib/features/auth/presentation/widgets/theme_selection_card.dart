import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ThemeSelectionCard extends StatelessWidget {
  final String selectedThemeMode;
  final ValueChanged<String> onThemeModeChanged;
  final bool isDark;

  const ThemeSelectionCard({
    super.key,
    required this.selectedThemeMode,
    required this.onThemeModeChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildThemeOption(
            title: 'System Default',
            value: 'system',
            icon: Icons.phone_android,
          ),
          _buildDivider(),
          _buildThemeOption(
            title: 'Light Mode',
            value: 'light',
            icon: Icons.wb_sunny_rounded,
          ),
          _buildDivider(),
          _buildThemeOption(
            title: 'Dark Mode',
            value: 'dark',
            icon: Icons.nights_stay_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 20,
      thickness: 0.5,
      color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
    );
  }

  Widget _buildThemeOption({
    required String title,
    required String value,
    required IconData icon,
  }) {
    final isSelected = selectedThemeMode == value;

    return InkWell(
      onTap: () => onThemeModeChanged(value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: isSelected
                      ? AppColors.theme
                      : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary),
                  size: 22,
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isSelected
                        ? AppColors.theme
                        : (isDark ? AppColors.darkText : AppColors.lightText),
                  ),
                ),
              ],
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.theme,
                size: 22,
              )
            else
              Icon(
                Icons.circle_outlined,
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
