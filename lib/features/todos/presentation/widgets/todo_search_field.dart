import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class TodoSearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final bool isDark;

  const TodoSearchField({
    super.key,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Search tasks...',
          prefixIcon: const Icon(Icons.search, color: AppColors.theme),
          filled: true,
          fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0,
            horizontal: 16,
          ),
        ),
      ),
    );
  }
}
