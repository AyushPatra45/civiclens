import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/verification_result.dart';
import '../../data/repositories/verification_repository.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../../services/ai_service.dart';

// ─── Service Providers ───────────────────────────────────────

final aiServiceProvider = Provider<AiService>((ref) {
  return AiService(ref.read(apiServiceProvider));
});

final verificationRepositoryProvider = Provider<VerificationRepository>((ref) {
  return VerificationRepository(ref.read(aiServiceProvider));
});

// ─── Verification State ──────────────────────────────────────

/// Verification notifier for handling AI fact-checking
class VerificationNotifier extends StateNotifier<AsyncValue<VerificationResult?>> {
  final VerificationRepository _repository;

  VerificationNotifier(this._repository) : super(const AsyncValue.data(null));

  /// Verify a text input
  Future<void> verify(String text, {String? userId}) async {
    if (text.trim().isEmpty) return;

    state = const AsyncValue.loading();
    try {
      final result = await _repository.verifyText(text, userId: userId);
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Clear the current result
  void clear() {
    state = const AsyncValue.data(null);
  }
}

final verificationNotifierProvider = StateNotifierProvider<
    VerificationNotifier, AsyncValue<VerificationResult?>>((ref) {
  return VerificationNotifier(ref.read(verificationRepositoryProvider));
});

/// Verification history for current user
final verificationHistoryProvider =
    FutureProvider.family<List<VerificationResult>, String>((ref, userId) async {
  return await ref
      .read(verificationRepositoryProvider)
      .getVerificationHistory(userId);
});

/// Daily fact-check feed
final dailyFactCheckProvider = FutureProvider<List<VerificationResult>>((ref) async {
  return await ref.read(verificationRepositoryProvider).getDailyFeed();
});
