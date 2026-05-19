import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/data/models/news_model.dart';
import '../../../politicians/data/models/politician_model.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../politicians/presentation/providers/politician_provider.dart';

// ─── Search Type ─────────────────────────────────────────────

enum SearchType { news, politicians, all }

final searchTypeProvider = StateProvider<SearchType>((ref) => SearchType.all);

// ─── Unified Search ──────────────────────────────────────────

final searchQueryProvider = StateProvider<String>((ref) => '');

/// Combined search results
final searchResultsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final type = ref.watch(searchTypeProvider);

  if (query.trim().isEmpty) {
    return {'news': <NewsModel>[], 'politicians': <PoliticianModel>[]};
  }

  final results = <String, dynamic>{};

  if (type == SearchType.all || type == SearchType.news) {
    try {
      results['news'] = await ref.read(newsRepositoryProvider).searchNews(query);
    } catch (_) {
      results['news'] = <NewsModel>[];
    }
  } else {
    results['news'] = <NewsModel>[];
  }

  if (type == SearchType.all || type == SearchType.politicians) {
    try {
      results['politicians'] =
          await ref.read(politicianRepositoryProvider).searchPoliticians(query);
    } catch (_) {
      results['politicians'] = <PoliticianModel>[];
    }
  } else {
    results['politicians'] = <PoliticianModel>[];
  }

  return results;
});
