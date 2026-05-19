import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/politician_model.dart';
import '../../data/repositories/politician_repository.dart';
import '../../../../services/api_service.dart';
import '../../../../services/ai_service.dart';
import '../../../../services/wikipedia_service.dart';
import '../../../home/presentation/providers/home_provider.dart';

// ─── Service Providers ───────────────────────────────────────

final wikipediaServiceProvider = Provider<WikipediaService>((ref) {
  return WikipediaService(ref.read(apiServiceProvider));
});

final aiServiceProvider = Provider<AiService>((ref) {
  return AiService(ref.read(apiServiceProvider));
});

// ─── Repository Provider ─────────────────────────────────────

final politicianRepositoryProvider = Provider<PoliticianRepository>((ref) {
  return PoliticianRepository(
    wikiService: ref.read(wikipediaServiceProvider),
    aiService: ref.read(aiServiceProvider),
  );
});

// ─── Filter State ────────────────────────────────────────────

final selectedStateFilterProvider = StateProvider<String?>((ref) => null);
final selectedPartyFilterProvider = StateProvider<String?>((ref) => null);

// ─── Politician Data Providers ───────────────────────────────

/// List of politicians with filters
final politiciansListProvider = FutureProvider<List<PoliticianModel>>((ref) async {
  final state = ref.watch(selectedStateFilterProvider);
  final party = ref.watch(selectedPartyFilterProvider);
  return await ref.read(politicianRepositoryProvider).getPoliticians(
        state: state,
        party: party,
      );
});

/// Single politician detail
final politicianDetailProvider =
    FutureProvider.family<PoliticianModel?, String>((ref, id) async {
  return await ref.read(politicianRepositoryProvider).getPoliticianById(id);
});

/// Search politicians
final politicianSearchQueryProvider = StateProvider<String>((ref) => '');

final politicianSearchResultsProvider =
    FutureProvider<List<PoliticianModel>>((ref) async {
  final query = ref.watch(politicianSearchQueryProvider);
  if (query.isEmpty) return [];
  return await ref.read(politicianRepositoryProvider).searchPoliticians(query);
});

// ─── Politician Actions ──────────────────────────────────────

class PoliticianNotifier extends StateNotifier<AsyncValue<List<PoliticianModel>>> {
  final PoliticianRepository _repository;

  PoliticianNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadPoliticians();
  }

  Future<void> loadPoliticians({String? state, String? party}) async {
    this.state = const AsyncValue.loading();
    try {
      final politicians = await _repository.getPoliticians(
        state: state,
        party: party,
      );
      this.state = AsyncValue.data(politicians);
    } catch (e, st) {
      this.state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    await loadPoliticians();
  }
}

final politicianNotifierProvider = StateNotifierProvider<PoliticianNotifier,
    AsyncValue<List<PoliticianModel>>>((ref) {
  return PoliticianNotifier(ref.read(politicianRepositoryProvider));
});
