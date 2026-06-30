import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'shimmer_placeholder.dart';

class TaskSkeletonLoader extends StatelessWidget {
  const TaskSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerPlaceholder(width: 140, height: 28),
          const SizedBox(height: 6),
          const ShimmerPlaceholder(width: 100, height: 14),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: isDark ? null : Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerPlaceholder(width: 120, height: 16),
                    ShimmerPlaceholder(width: 80, height: 16),
                  ],
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: const ShimmerPlaceholder(
                    width: double.infinity,
                    height: 8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Row(
            children: [
              ShimmerPlaceholder(
                width: 60,
                height: 32,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              SizedBox(width: 8),
              ShimmerPlaceholder(
                width: 80,
                height: 32,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              SizedBox(width: 8),
              ShimmerPlaceholder(
                width: 90,
                height: 32,
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerPlaceholder(
                      width: 24,
                      height: 24,
                      borderRadius: BorderRadius.all(Radius.circular(8)),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShimmerPlaceholder(width: 160, height: 16),
                          SizedBox(height: 8),
                          ShimmerPlaceholder(
                            width: double.infinity,
                            height: 13,
                          ),
                          SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ShimmerPlaceholder(width: 80, height: 12),
                              ShimmerPlaceholder(
                                width: 70,
                                height: 20,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
