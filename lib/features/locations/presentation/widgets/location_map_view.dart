import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/theme/app_colors.dart';

class LocationMapView extends StatelessWidget {
  final MapController mapController;
  final LatLng mapCenter;
  final double radiusM;
  final bool hasValidCoords;
  final ValueChanged<LatLng>? onTap;

  const LocationMapView({
    super.key,
    required this.mapController,
    required this.mapCenter,
    required this.radiusM,
    required this.hasValidCoords,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: mapCenter,
            initialZoom: 14.5,
            onTap: (tapPosition, point) {
              if (onTap != null) {
                onTap!(point);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.fieldtrack.app',
            ),
            if (hasValidCoords) ...[
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: mapCenter,
                    color: AppColors.theme.withValues(alpha: 0.15),
                    borderColor: AppColors.theme,
                    borderStrokeWidth: 2,
                    useRadiusInMeter: true,
                    radius: radiusM,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: mapCenter,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_on,
                      color: AppColors.theme,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
