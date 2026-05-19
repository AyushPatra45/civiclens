import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../../../home/presentation/widgets/news_card.dart';
import '../../../politicians/presentation/widgets/politician_card.dart';
import '../providers/bookmarks_provider.dart';

/// Bookmarks screen with tabs for news and politicians
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkedNewsAsync = ref.watch(bookmarkedNewsProvider);
    final savedPoliticiansAsync = ref.watch(savedPoliticiansProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.article_rounded), text: 'News'),
            Tab(icon: Icon(Icons.person_rounded), text: 'Politicians'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Bookmarked News
          bookmarkedNewsAsync.when(
            data: (news) {
              if (news.isEmpty) {
                return AppErrorWidget.empty(
                  title: 'No bookmarked articles',
                  message: 'Tap the bookmark icon on articles to save them here',
                );
              }
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(bookmarkedNewsProvider),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: news.length,
                  itemBuilder: (_, i) => NewsCard(news: news[i], index: i),
                ),
              );
            },
            loading: () => SkeletonLoader.list(itemCount: 4),
            error: (e, _) => AppErrorWidget(message: e.toString(), onRetry: () => ref.invalidate(bookmarkedNewsProvider)),
          ),

          // Saved Politicians
          savedPoliticiansAsync.when(
            data: (politicians) {
              if (politicians.isEmpty) {
                return AppErrorWidget.empty(
                  title: 'No saved politicians',
                  message: 'Save politician profiles to track them here',
                );
              }
              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(savedPoliticiansProvider),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 100),
                  itemCount: politicians.length,
                  itemBuilder: (_, i) => PoliticianCard(politician: politicians[i], index: i),
                ),
              );
            },
            loading: () => SkeletonLoader.list(itemCount: 4, itemBuilder: SkeletonLoader.politicianCard),
            error: (e, _) => AppErrorWidget(message: e.toString(), onRetry: () => ref.invalidate(savedPoliticiansProvider)),
          ),
        ],
      ),
    );
  }
}
