import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/data/models/news_model.dart';
import '../../../politicians/data/models/politician_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../politicians/presentation/providers/politician_provider.dart';
import '../../../../services/firebase_service.dart';

// ─── Bookmarks Provider ──────────────────────────────────────

/// Bookmarked news articles
final bookmarkedNewsProvider = FutureProvider<List<NewsModel>>((ref) async {
  final userData = await ref.watch(currentUserProvider.future);
  if (userData == null) return [];

  return await ref
      .read(newsRepositoryProvider)
      .getBookmarkedNews(userData.bookmarkedNews);
});

/// Saved politicians
final savedPoliticiansProvider =
    FutureProvider<List<PoliticianModel>>((ref) async {
  final userData = await ref.watch(currentUserProvider.future);
  if (userData == null) return [];

  return await ref
      .read(politicianRepositoryProvider)
      .getSavedPoliticians(userData.savedPoliticians);
});

// ─── Bookmark Actions ────────────────────────────────────────

class BookmarkNotifier extends StateNotifier<Set<String>> {
  final FirebaseService _firebaseService;
  final String _userId;

  BookmarkNotifier(this._firebaseService, this._userId) : super({});

  /// Initialize bookmarks from user data
  void initBookmarks(List<String> bookmarks) {
    state = bookmarks.toSet();
  }

  /// Toggle news bookmark
  Future<void> toggleNewsBookmark(String newsId) async {
    final wasBookmarked = state.contains(newsId);
    // Optimistic update
    if (wasBookmarked) {
      state = {...state}..remove(newsId);
    } else {
      state = {...state, newsId};
    }

    try {
      await _firebaseService.toggleBookmark(_userId, newsId);
    } catch (_) {
      // Revert on failure
      if (wasBookmarked) {
        state = {...state, newsId};
      } else {
        state = {...state}..remove(newsId);
      }
    }
  }

  bool isBookmarked(String newsId) => state.contains(newsId);
}

final bookmarkNotifierProvider =
    StateNotifierProvider<BookmarkNotifier, Set<String>>((ref) {
  final user = ref.watch(authStateProvider).value;
  final firebaseService = ref.read(firebaseServiceProvider);
  return BookmarkNotifier(firebaseService, user?.uid ?? '');
});
