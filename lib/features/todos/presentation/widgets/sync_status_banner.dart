import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class SyncStatusBanner extends StatelessWidget {
  final bool isOffline;
  final bool isSyncing;
  final int pendingCount;
  final VoidCallback onSyncPressed;

  const SyncStatusBanner({
    super.key,
    required this.isOffline,
    required this.isSyncing,
    required this.pendingCount,
    required this.onSyncPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (isSyncing) {
      return Container(
        color: AppColors.theme.withValues(alpha: 0.15),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.theme),
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Syncing changes to server...',
              style: TextStyle(
                color: AppColors.theme,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    if (isOffline) {
      return Container(
        color: Colors.amber.shade900.withValues(alpha: 0.15),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.wifi_off_outlined,
              color: Colors.amber.shade700,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Offline Mode - changes cached locally ($pendingCount pending)',
                style: TextStyle(
                  color: Colors.amber.shade700,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (pendingCount > 0) {
      return Container(
        color: AppColors.theme.withValues(alpha: 0.1),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$pendingCount changes ready to sync',
              style: const TextStyle(
                color: AppColors.theme,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton.icon(
              onPressed: onSyncPressed,
              icon: const Icon(Icons.sync, size: 16, color: AppColors.theme),
              label: const Text(
                'Sync Now',
                style: TextStyle(
                  color: AppColors.theme,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
