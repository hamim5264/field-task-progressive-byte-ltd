import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'shimmer_placeholder.dart';

class SyncSkeletonLoader extends StatelessWidget {
  const SyncSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerPlaceholder(width: 100, height: 28),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: isDark ? null : Border.all(color: Colors.grey.shade100),
            ),
            child: const Row(
              children: [
                ShimmerPlaceholder(
                  width: 24,
                  height: 24,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerPlaceholder(width: 100, height: 14),
                    SizedBox(height: 6),
                    ShimmerPlaceholder(width: 180, height: 12),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: isDark ? null : Border.all(color: Colors.grey.shade100),
            ),
            child: const Row(
              children: [
                ShimmerPlaceholder(
                  width: 44,
                  height: 44,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerPlaceholder(width: 140, height: 16),
                    SizedBox(height: 6),
                    ShimmerPlaceholder(width: 160, height: 12),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          const ShimmerPlaceholder(width: 130, height: 12),
          const SizedBox(height: 16),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 2,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isDark
                      ? null
                      : Border.all(color: Colors.grey.shade100),
                ),
                padding: const EdgeInsets.all(16),
                child: const Row(
                  children: [
                    ShimmerPlaceholder(
                      width: 40,
                      height: 40,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerPlaceholder(width: 140, height: 16),
                          SizedBox(height: 6),
                          ShimmerPlaceholder(width: 120, height: 12),
                        ],
                      ),
                    ),
                    ShimmerPlaceholder(
                      width: 70,
                      height: 20,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 32),

          const ShimmerPlaceholder(
            width: double.infinity,
            height: 50,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ],
      ),
    );
  }
}
