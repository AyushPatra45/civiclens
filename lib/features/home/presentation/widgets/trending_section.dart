import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/helpers.dart';
import '../../data/models/news_model.dart';

/// Horizontal trending news section with gradient cards
class TrendingSection extends StatelessWidget {
  final List<NewsModel> trendingNews;
  final ValueChanged<NewsModel>? onNewsTap;

  const TrendingSection({super.key, required this.trendingNews, this.onNewsTap});

  @override
  Widget build(BuildContext context) {
    if (trendingNews.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.trending_up_rounded, color: AppColors.accent, size: 22),
              const SizedBox(width: 8),
              Text('Trending Now', style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              TextButton(onPressed: () {}, child: const Text('See All')),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: trendingNews.length.clamp(0, 8),
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final news = trendingNews[index];
              return _TrendingCard(news: news, index: index, onTap: () => onNewsTap?.call(news));
            },
          ),
        ),
      ],
    );
  }
}

class _TrendingCard extends StatelessWidget {
  final NewsModel news;
  final int index;
  final VoidCallback? onTap;

  const _TrendingCard({required this.news, required this.index, this.onTap});

  @override
  Widget build(BuildContext context) {
    final gradients = [
      const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFF8E7CF8)]),
      const LinearGradient(colors: [Color(0xFF00B894), Color(0xFF55EFC4)]),
      const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)]),
      const LinearGradient(colors: [Color(0xFF0984E3), Color(0xFF74B9FF)]),
      const LinearGradient(colors: [Color(0xFFFFA726), Color(0xFFFFCC02)]),
    ];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: gradients[index % gradients.length],
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(8)),
                  child: Text('#${index + 1} Trending', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
                const Spacer(),
                Text(Helpers.timeAgo(news.publishedAt), style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 11)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              news.title,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.source_rounded, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Expanded(child: Text(news.source, style: const TextStyle(color: Colors.white70, fontSize: 12), overflow: TextOverflow.ellipsis)),
              ],
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: (index * 100).ms)
        .slideX(begin: 0.15, end: 0, duration: 400.ms, delay: (index * 100).ms);
  }
}
