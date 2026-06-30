import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../todos/presentation/widgets/shimmer_placeholder.dart';

class LocationSkeletonLoader extends StatelessWidget {
  const LocationSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isDark ? null : Border.all(color: Colors.grey.shade100),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const ShimmerPlaceholder(
                width: 48,
                height: 48,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              const SizedBox(width: 16),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerPlaceholder(width: 150, height: 16),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        ShimmerPlaceholder(width: 14, height: 14),
                        SizedBox(width: 4),
                        ShimmerPlaceholder(width: 110, height: 13),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        ShimmerPlaceholder(
                          width: 80,
                          height: 20,
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        SizedBox(width: 8),
                        ShimmerPlaceholder(
                          width: 60,
                          height: 20,
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              Icon(
                Icons.chevron_right,
                color: isDark ? Colors.white12 : Colors.grey.shade200,
                size: 20,
              ),
            ],
          ),
        );
      },
    );
  }
}
