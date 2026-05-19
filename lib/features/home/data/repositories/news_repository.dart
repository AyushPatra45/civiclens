import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';

import '../../../../services/news_api_service.dart';
import '../models/news_model.dart';

/// Repository handling news data from Firestore and NewsAPI
class NewsRepository {
  
  final NewsApiService _newsApiService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // In-memory cache — per category
  final Map<String, List<NewsModel>> _categoryCache = {};
  final Map<String, DateTime> _categoryCacheTimes = {};
  final Map<String, NewsModel> _apiNewsCache = {};

  NewsRepository(this._newsApiService);

  /// Fetch latest news (from Firestore first, then API as fallback)
  Future<List<NewsModel>> getLatestNews({
    int limit = 40,
    String? category,
    bool forceRefresh = false,
  }) async {
    final cacheKey = category ?? 'All';

    // Check cache
    if (!forceRefresh &&
        _categoryCache.containsKey(cacheKey) &&
        _categoryCacheTimes.containsKey(cacheKey) &&
        DateTime.now().difference(_categoryCacheTimes[cacheKey]!) < AppConstants.newsCacheDuration) {
      return _categoryCache[cacheKey]!;
    }

    try {
      // Try Firestore first
      Query query = _firestore
          .collection(AppConstants.newsCollection)
          .orderBy('publishedAt', descending: true)
          .limit(limit);

      if (category != null && category != 'All') {
        query = query.where('category', isEqualTo: category);
      }

      try {
        final snapshot = await query.get();

        if (snapshot.docs.isNotEmpty) {
          final news = snapshot.docs
              .map((doc) => NewsModel.fromFirestore(doc))
              .toList();
          _categoryCache[cacheKey] = news;
          _categoryCacheTimes[cacheKey] = DateTime.now();
          for (var n in news) {
            _apiNewsCache[n.id] = n;
          }
          return news;
        }
      } catch (firestoreError) {
        // Continue to fallback
      }

      // Fallback to NewsAPI
      final apiNews = await _newsApiService.getTopHeadlines(
        pageSize: limit,
        category: category,
      );
      _categoryCache[cacheKey] = apiNews;
      _categoryCacheTimes[cacheKey] = DateTime.now();
      for (var n in apiNews) {
        _apiNewsCache[n.id] = n;
      }
      return apiNews;
    } catch (e) {
      // Return cached data if available
      if (_categoryCache.containsKey(cacheKey)) return _categoryCache[cacheKey]!;
      throw Exception('Failed to fetch news: $e');
    }
  }

  /// Get a single news article by ID
  Future<NewsModel?> getNewsById(String newsId) async {
    // Check global API cache first (crucial for NewsAPI articles not in Firestore)
    if (_apiNewsCache.containsKey(newsId)) {
      return _apiNewsCache[newsId];
    }
    
    // Check all category caches
    for (final newsList in _categoryCache.values) {
      try {
        final cached = newsList.firstWhere((n) => n.id == newsId);
        return cached;
      } catch (_) {
        // Not in this cache, try next
      }
    }

    try {
      final doc = await _firestore
          .collection(AppConstants.newsCollection)
          .doc(newsId)
          .get();
      if (doc.exists) {
        return NewsModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch news article: $e');
    }
  }

  /// Search news
  Future<List<NewsModel>> searchNews(String query) async {
    try {
      try {
        // Search Firestore
        final snapshot = await _firestore
            .collection(AppConstants.newsCollection)
            .where('tags', arrayContains: query.toLowerCase())
            .limit(AppConstants.searchResultsLimit)
            .get();

        if (snapshot.docs.isNotEmpty) {
          return snapshot.docs.map((doc) => NewsModel.fromFirestore(doc)).toList();
        }
      } catch (e) {
        // Continue to fallback
      }

      // Fallback to NewsAPI search
      final apiNews = await _newsApiService.searchNews(query: query);
      for (var n in apiNews) {
        _apiNewsCache[n.id] = n;
      }
      return apiNews;
    } catch (e) {
      throw Exception('Failed to search news: $e');
    }
  }

  /// Get trending topics/news
  Future<List<NewsModel>> getTrendingNews({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.newsCollection)
          .orderBy('views', descending: true)
          .limit(limit)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) => NewsModel.fromFirestore(doc)).toList();
      }

      // Fallback
      final apiNews = await _newsApiService.getTopHeadlines(pageSize: limit);
      for (var n in apiNews) {
        _apiNewsCache[n.id] = n;
      }
      return apiNews;
    } catch (e) {
      return [];
    }
  }

  /// Get bookmarked news for a user
  Future<List<NewsModel>> getBookmarkedNews(List<String> newsIds) async {
    if (newsIds.isEmpty) return [];

    try {
      // Firestore limits 'whereIn' to 30 items at a time
      final List<NewsModel> results = [];
      for (var i = 0; i < newsIds.length; i += 30) {
        final batch = newsIds.sublist(
          i,
          i + 30 > newsIds.length ? newsIds.length : i + 30,
        );
        final snapshot = await _firestore
            .collection(AppConstants.newsCollection)
            .where(FieldPath.documentId, whereIn: batch)
            .get();
        results.addAll(
          snapshot.docs.map((doc) => NewsModel.fromFirestore(doc)),
        );
      }
      return results;
    } catch (e) {
      return [];
    }
  }

  /// Add news article (admin)
  Future<String> addNews(NewsModel news) async {
    final docRef = await _firestore
        .collection(AppConstants.newsCollection)
        .add(news.toFirestore());
    return docRef.id;
  }

  /// Update news article (admin)
  Future<void> updateNews(String newsId, Map<String, dynamic> data) async {
    await _firestore
        .collection(AppConstants.newsCollection)
        .doc(newsId)
        .update(data);
  }

  /// Delete news article (admin)
  Future<void> deleteNews(String newsId) async {
    await _firestore
        .collection(AppConstants.newsCollection)
        .doc(newsId)
        .delete();
  }
}
