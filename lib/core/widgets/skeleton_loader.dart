import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';

/// Skeleton loading shimmer widget for premium loading states
class SkeletonLoader extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsets? margin;

  const SkeletonLoader({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 12,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? AppColors.darkShimmerBase : AppColors.lightShimmerBase,
      highlightColor: isDark ? AppColors.darkShimmerHighlight : AppColors.lightShimmerHighlight,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  /// News card skeleton
  static Widget newsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonLoader(height: 180, borderRadius: 16),
          const SizedBox(height: 12),
          const SkeletonLoader(height: 20, width: 250),
          const SizedBox(height: 8),
          const SkeletonLoader(height: 14, width: 180),
          const SizedBox(height: 8),
          Row(
            children: [
              const SkeletonLoader(height: 14, width: 80),
              const SizedBox(width: 12),
              const SkeletonLoader(height: 14, width: 60),
            ],
          ),
        ],
      ),
    );
  }

  /// Politician card skeleton
  static Widget politicianCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const SkeletonLoader(height: 60, width: 60, borderRadius: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SkeletonLoader(height: 18, width: 150),
                SizedBox(height: 8),
                SkeletonLoader(height: 14, width: 100),
                SizedBox(height: 6),
                SkeletonLoader(height: 12, width: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// List skeleton
  static Widget list({int itemCount = 5, Widget Function()? itemBuilder}) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (_, _) => itemBuilder?.call() ?? newsCard(),
    );
  }
}
