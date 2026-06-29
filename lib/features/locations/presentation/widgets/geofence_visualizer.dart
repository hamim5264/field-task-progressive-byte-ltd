import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class GeofenceVisualizer extends StatelessWidget {
  final double radiusM;

  const GeofenceVisualizer({super.key, required this.radiusM});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: AppColors.theme.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.theme.withOpacity(0.2), width: 1.5),
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer pulsing circle indicator
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 140 * (radiusM / 200).clamp(0.5, 1.2),
              height: 140 * (radiusM / 200).clamp(0.5, 1.2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.theme.withOpacity(0.15),
                border: Border.all(color: AppColors.theme, width: 2),
              ),
            ),
            // Pin icon
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on,
                  color: AppColors.theme,
                  size: 44,
                ),
                SizedBox(height: 4),
                Text(
                  'Center Point',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.theme,
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 12,
              child: Text(
                'Geofence Radius: ${radiusM.toInt()} meters',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
