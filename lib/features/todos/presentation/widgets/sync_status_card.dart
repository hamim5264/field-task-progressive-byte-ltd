import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SyncStatusCard extends StatelessWidget {
  final bool isOffline;
  final bool isDark;

  const SyncStatusCard({
    super.key,
    required this.isOffline,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          Icon(
            isOffline ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
            size: 48,
            color: isOffline ? AppColors.error : AppColors.success,
          ),
          const SizedBox(height: 12),
          Text(
            isOffline ? 'You are Offline' : 'Connected to Server',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.lightText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isOffline
                ? 'Changes will be saved locally and synced when you are online.'
                : 'All updates are synced with the live server database.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
