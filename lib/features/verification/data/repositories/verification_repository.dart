import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../services/ai_service.dart';
import '../models/verification_result.dart';

/// Repository handling AI verification operations
class VerificationRepository {
  final AiService _aiService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  VerificationRepository(this._aiService);

  /// Verify a news text using AI
  Future<VerificationResult> verifyText(String text, {String? userId}) async {
    final result = await _aiService.verifyNews(text, userId: userId);

    // Save to Firestore for history
    try {
      final docRef = await _firestore
          .collection(AppConstants.factChecksCollection)
          .add(result.toFirestore());

      return VerificationResult(
        id: docRef.id,
        inputText: result.inputText,
        trustScore: result.trustScore,
        factCheckResult: result.factCheckResult,
        biasAnalysis: result.biasAnalysis,
        biasScore: result.biasScore,
        sourceReliability: result.sourceReliability,
        aiExplanation: result.aiExplanation,
        trustedSources: result.trustedSources,
        contradictingSources: result.contradictingSources,
        analyzedAt: result.analyzedAt,
        userId: userId,
      );
    } catch (_) {
      return result; // Return result even if save fails
    }
  }

  /// Get verification history for a user
  Future<List<VerificationResult>> getVerificationHistory(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.factChecksCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('analyzedAt', descending: true)
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => VerificationResult.fromFirestore(doc))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Generate an AI summary for an article
  Future<String> generateSummary(String content) async {
    return await _aiService.generateSummary(content);
  }

  /// Get the daily fact-check feed
  Future<List<VerificationResult>> getDailyFeed() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      final snapshot = await _firestore
          .collection(AppConstants.factChecksCollection)
          .where('analyzedAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .orderBy('analyzedAt', descending: true)
          .limit(20)
          .get();

      return snapshot.docs
          .map((doc) => VerificationResult.fromFirestore(doc))
          .toList();
    } catch (e) {
      return [];
    }
  }
}
