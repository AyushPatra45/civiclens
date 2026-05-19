import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/news_model.dart';
import '../../data/repositories/news_repository.dart';

import '../../../../services/api_service.dart';
import '../../../../services/news_api_service.dart';

// ─── Service Providers ───────────────────────────────────────

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final newsApiServiceProvider = Provider<NewsApiService>((ref) {
  return NewsApiService(ref.read(apiServiceProvider));
});

final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  return NewsRepository(
    
    ref.read(newsApiServiceProvider),
  );
});

// ─── News Data Providers ─────────────────────────────────────

/// Selected news category
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

/// Latest news articles
final latestNewsProvider = FutureProvider<List<NewsModel>>((ref) async {
  final category = ref.watch(selectedCategoryProvider);
  return await ref.read(newsRepositoryProvider).getLatestNews(
        category: category == 'All' ? null : category,
      );
});

/// Trending news
final trendingNewsProvider = FutureProvider<List<NewsModel>>((ref) async {
  return await ref.read(newsRepositoryProvider).getTrendingNews();
});

/// News detail by ID
final newsDetailProvider =
    FutureProvider.family<NewsModel?, String>((ref, id) async {
  return await ref.read(newsRepositoryProvider).getNewsById(id);
});

/// Search news
final newsSearchQueryProvider = StateProvider<String>((ref) => '');

final newsSearchResultsProvider = FutureProvider<List<NewsModel>>((ref) async {
  final query = ref.watch(newsSearchQueryProvider);
  if (query.isEmpty) return [];
  return await ref.read(newsRepositoryProvider).searchNews(query);
});

// ─── News Actions Notifier ───────────────────────────────────

class NewsNotifier extends StateNotifier<AsyncValue<List<NewsModel>>> {
  final NewsRepository _repository;

  NewsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadNews();
  }

  Future<void> loadNews({String? category, bool forceRefresh = false}) async {
    state = const AsyncValue.loading();
    try {
      final news = await _repository.getLatestNews(
        category: category,
        forceRefresh: forceRefresh,
      );
      state = AsyncValue.data(news);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    await loadNews(forceRefresh: true);
  }
}

final newsNotifierProvider =
    StateNotifierProvider<NewsNotifier, AsyncValue<List<NewsModel>>>((ref) {
  return NewsNotifier(ref.read(newsRepositoryProvider));
});
