import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/routes/app_router.dart';
import '../../data/models/news_model.dart';

/// Animated news card widget for the home feed
class NewsCard extends StatelessWidget {
  final NewsModel news;
  final int index;
  final VoidCallback? onTap;
  final VoidCallback? onBookmark;
  final bool isBookmarked;

  const NewsCard({
    super.key,
    required this.news,
    this.index = 0,
    this.onTap,
    this.onBookmark,
    this.isBookmarked = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap ?? () => Navigator.pushNamed(context, AppRouter.newsDetail, arguments: {'id': news.id}),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: (isDark ? AppColors.darkDivider : AppColors.lightDivider).withValues(alpha: 0.5)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (news.imageUrl != null)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                    child: CachedNetworkImage(
                      imageUrl: news.imageUrl!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(height: 180, color: isDark ? AppColors.darkSurface : AppColors.lightShimmerBase),
                      errorWidget: (_, _, _) => Container(
                        height: 180,
                        color: isDark ? AppColors.darkSurface : AppColors.lightShimmerBase,
                        child: const Icon(Icons.image_not_supported_rounded, size: 40),
                      ),
                    ),
                  ),
                  // Verification badge
                  Positioned(
                    top: 12,
                    left: 12,
                    child: _buildVerificationBadge(),
                  ),
                  // Bookmark button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: onBookmark,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & time
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(news.category, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ),
                      const Spacer(),
                      Icon(Icons.access_time_rounded, size: 14, color: Theme.of(context).textTheme.bodySmall?.color),
                      const SizedBox(width: 4),
                      Text(Helpers.timeAgo(news.publishedAt), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Title
                  Text(
                    news.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Description
                  Text(
                    news.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  // Source & trust score
                  Row(
                    children: [
                      Icon(Icons.source_rounded, size: 14, color: Theme.of(context).textTheme.bodySmall?.color),
                      const SizedBox(width: 4),
                      Expanded(child: Text(news.source, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
                      if (news.trustScore != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.getTrustScoreColor(news.trustScore!).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_rounded, size: 12, color: AppColors.getTrustScoreColor(news.trustScore!)),
                              const SizedBox(width: 4),
                              Text('${news.trustScore!.toInt()}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.getTrustScoreColor(news.trustScore!))),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: (index * 100).ms)
        .slideY(begin: 0.08, end: 0, duration: 400.ms, delay: (index * 100).ms, curve: Curves.easeOutCubic);
  }

  Widget _buildVerificationBadge() {
    Color bgColor;
    Color textColor;
    IconData icon;
    String label;

    if (news.isFake) {
      bgColor = AppColors.fake;
      textColor = Colors.white;
      icon = Icons.dangerous_rounded;
      label = 'Fake';
    } else if (news.isVerified) {
      bgColor = AppColors.verified;
      textColor = Colors.white;
      icon = Icons.verified_rounded;
      label = 'Verified';
    } else {
      bgColor = AppColors.warning;
      textColor = Colors.white;
      icon = Icons.help_outline_rounded;
      label = 'Unverified';
    }
    
    if (news.trustScore != null) {
      label = 'AI $label';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: textColor)),
        ],
      ),
    ).animate(onPlay: (controller) => controller.repeat(reverse: true)).shimmer(duration: 2000.ms, color: Colors.white.withValues(alpha: 0.3));
  }
}
