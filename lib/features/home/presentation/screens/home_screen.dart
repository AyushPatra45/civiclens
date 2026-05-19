import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../../../../core/widgets/error_widget.dart';
import '../providers/home_provider.dart';
import '../widgets/news_card.dart';
import '../widgets/category_chips.dart';
import '../widgets/trending_section.dart';

/// Home dashboard screen with news feed, trending, and categories
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final newsAsync = ref.watch(latestNewsProvider);
    final trendingAsync = ref.watch(trendingNewsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(latestNewsProvider);
          ref.invalidate(trendingNewsProvider);
        },
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverToBoxAdapter(child: _buildHeader(context)),
            // Search bar
            SliverToBoxAdapter(child: _buildSearchBar(context)),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            // Trending section
            SliverToBoxAdapter(
              child: trendingAsync.when(
                data: (trending) => TrendingSection(
                  trendingNews: trending,
                  onNewsTap: (news) => Navigator.pushNamed(context, AppRouter.newsDetail, arguments: {'id': news.id}),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
            // Category chips
            SliverToBoxAdapter(
              child: CategoryChips(
                selectedCategory: selectedCategory,
                onCategorySelected: (cat) => ref.read(selectedCategoryProvider.notifier).state = cat,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            // Section title
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Latest News', style: Theme.of(context).textTheme.headlineSmall),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            // News feed
            newsAsync.when(
              data: (news) {
                if (news.isEmpty) {
                  return SliverFillRemaining(
                    child: AppErrorWidget.empty(
                      title: 'No news found',
                      message: 'Try selecting a different category',
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => NewsCard(news: news[index], index: index),
                    childCount: news.length,
                  ),
                );
              },
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, _) => SkeletonLoader.newsCard(),
                  childCount: 5,
                ),
              ),
              error: (error, _) => SliverFillRemaining(
                child: AppErrorWidget(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(latestNewsProvider),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20, right: 20, bottom: 8,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CivicLens', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('Stay informed. Stay aware.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary)),
            ],
          ).animate().fadeIn(duration: 400.ms),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 26),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline_rounded, size: 26),
            onPressed: () => Navigator.pushNamed(context, AppRouter.profile),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, AppRouter.search),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: Theme.of(context).textTheme.bodySmall?.color, size: 22),
              const SizedBox(width: 12),
              Text('Search news, politicians...', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).textTheme.bodySmall?.color)),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }
}
