import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/todo.dart';

class SyncQueueList extends StatelessWidget {
  final List<Todo> pendingTodos;
  final bool isDark;

  const SyncQueueList({
    super.key,
    required this.pendingTodos,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (pendingTodos.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkCard.withValues(alpha: 0.5)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 32,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              'Everything is up to date!',
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: pendingTodos.length,
      itemBuilder: (context, index) {
        final todo = pendingTodos[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: isDark ? AppColors.darkCard : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            leading: Icon(
              todo.isCompleted
                  ? Icons.check_box
                  : Icons.check_box_outline_blank,
              color: AppColors.theme,
            ),
            title: Text(
              todo.title,
              style: TextStyle(
                color: isDark ? Colors.white : AppColors.lightText,
              ),
            ),
            trailing: const Icon(
              Icons.cloud_upload_outlined,
              color: Colors.amber,
              size: 20,
            ),
          ),
        );
      },
    );
  }
}
