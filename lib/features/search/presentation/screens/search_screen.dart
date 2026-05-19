import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';

import '../../../../core/widgets/error_widget.dart';
import '../../../home/presentation/widgets/news_card.dart';
import '../../../politicians/presentation/widgets/politician_card.dart';
import '../../../home/data/models/news_model.dart';
import '../../../politicians/data/models/politician_model.dart';
import '../providers/search_provider.dart';

/// Unified search screen for news and politicians
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchResultsProvider);
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => Navigator.pop(context)),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      onChanged: (q) => ref.read(searchQueryProvider.notifier).state = q,
                      decoration: InputDecoration(
                        hintText: 'Search news, politicians...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 22),
                        suffixIcon: query.isNotEmpty ? IconButton(icon: const Icon(Icons.clear_rounded), onPressed: () { _searchController.clear(); ref.read(searchQueryProvider.notifier).state = ''; }) : null,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms),

            // Tabs
            TabBar(
              controller: _tabController,
              onTap: (i) => ref.read(searchTypeProvider.notifier).state = SearchType.values[i],
              labelColor: AppColors.primary,
              tabs: const [Tab(text: 'All'), Tab(text: 'News'), Tab(text: 'Politicians')],
            ),

            // Results
            Expanded(
              child: query.isEmpty
                  ? _buildEmptySearch(context)
                  : resultsAsync.when(
                      data: (results) {
                        final news = results['news'] as List<NewsModel>? ?? [];
                        final politicians = results['politicians'] as List<PoliticianModel>? ?? [];
                        if (news.isEmpty && politicians.isEmpty) {
                          return AppErrorWidget.empty(title: 'No results found', message: 'Try a different search term');
                        }
                        return TabBarView(controller: _tabController, children: [
                          _buildAllResults(news, politicians),
                          _buildNewsList(news),
                          _buildPoliticiansList(politicians),
                        ]);
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => AppErrorWidget(message: e.toString()),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySearch(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.search_rounded, size: 64, color: AppColors.primary.withValues(alpha: 0.2)),
        const SizedBox(height: 16),
        Text('Search for anything', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('Find news articles or politician profiles', style: Theme.of(context).textTheme.bodyMedium),
      ]),
    );
  }

  Widget _buildAllResults(List<NewsModel> news, List<PoliticianModel> politicians) {
    return ListView(
      children: [
        if (politicians.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text('Politicians', style: Theme.of(context).textTheme.titleMedium)),
          ...politicians.take(3).map((p) => PoliticianCard(politician: p)),
        ],
        if (news.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text('News', style: Theme.of(context).textTheme.titleMedium)),
          ...news.take(10).map((n) => NewsCard(news: n)),
        ],
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildNewsList(List<NewsModel> news) {
    return ListView.builder(itemCount: news.length, itemBuilder: (_, i) => NewsCard(news: news[i], index: i));
  }

  Widget _buildPoliticiansList(List<PoliticianModel> politicians) {
    return ListView.builder(itemCount: politicians.length, itemBuilder: (_, i) => PoliticianCard(politician: politicians[i], index: i));
  }
}
