import 'package:cloud_firestore/cloud_firestore.dart';

/// AI verification result model for CivicLens
class VerificationResult {
  final String id;
  final String inputText;
  final double trustScore; // 0-100
  final String factCheckResult; // 'true', 'false', 'partially_true', 'unverified'
  final String biasAnalysis;
  final double biasScore; // -1.0 (far left) to 1.0 (far right)
  final String sourceReliability;
  final String aiExplanation;
  final List<String> trustedSources;
  final List<String> contradictingSources;
  final List<String> keyFacts;
  final double sentimentScore; // -1.0 (negative) to 1.0 (positive)
  final List<String> manipulationTechniques;
  final List<String> verifiedClaims;
  final List<String> unverifiedClaims;
  final Map<String, dynamic>? additionalData;
  final DateTime analyzedAt;
  final String? userId;

  const VerificationResult({
    required this.id,
    required this.inputText,
    required this.trustScore,
    required this.factCheckResult,
    required this.biasAnalysis,
    this.biasScore = 0.0,
    required this.sourceReliability,
    required this.aiExplanation,
    this.trustedSources = const [],
    this.contradictingSources = const [],
    this.keyFacts = const [],
    this.sentimentScore = 0.0,
    this.manipulationTechniques = const [],
    this.verifiedClaims = const [],
    this.unverifiedClaims = const [],
    this.additionalData,
    required this.analyzedAt,
    this.userId,
  });

  /// Create from Firestore document
  factory VerificationResult.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VerificationResult(
      id: doc.id,
      inputText: data['inputText'] ?? '',
      trustScore: (data['trustScore'] as num?)?.toDouble() ?? 0,
      factCheckResult: data['factCheckResult'] ?? 'unverified',
      biasAnalysis: data['biasAnalysis'] ?? '',
      biasScore: (data['biasScore'] as num?)?.toDouble() ?? 0,
      sourceReliability: data['sourceReliability'] ?? 'Unknown',
      aiExplanation: data['aiExplanation'] ?? '',
      trustedSources: List<String>.from(data['trustedSources'] ?? []),
      contradictingSources: List<String>.from(data['contradictingSources'] ?? []),
      keyFacts: List<String>.from(data['keyFacts'] ?? []),
      sentimentScore: (data['sentimentScore'] as num?)?.toDouble() ?? 0,
      manipulationTechniques: List<String>.from(data['manipulationTechniques'] ?? []),
      verifiedClaims: List<String>.from(data['verifiedClaims'] ?? []),
      unverifiedClaims: List<String>.from(data['unverifiedClaims'] ?? []),
      additionalData: data['additionalData'] as Map<String, dynamic>?,
      analyzedAt: (data['analyzedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      userId: data['userId'],
    );
  }

  /// Create from AI API response
  factory VerificationResult.fromAiResponse(
    String inputText,
    Map<String, dynamic> response, {
    String? userId,
  }) {
    return VerificationResult(
      id: '',
      inputText: inputText,
      trustScore: (response['trustScore'] as num?)?.toDouble() ?? 50,
      factCheckResult: response['factCheckResult'] ?? 'unverified',
      biasAnalysis: response['biasAnalysis'] ?? 'Unable to determine bias.',
      biasScore: (response['biasScore'] as num?)?.toDouble() ?? 0,
      sourceReliability: response['sourceReliability'] ?? 'Unknown',
      aiExplanation: response['aiExplanation'] ?? 'Analysis not available.',
      trustedSources: List<String>.from(response['trustedSources'] ?? []),
      contradictingSources: List<String>.from(response['contradictingSources'] ?? []),
      keyFacts: List<String>.from(response['keyFacts'] ?? []),
      sentimentScore: (response['sentimentScore'] as num?)?.toDouble() ?? 0,
      manipulationTechniques: List<String>.from(response['manipulationTechniques'] ?? []),
      verifiedClaims: List<String>.from(response['verifiedClaims'] ?? []),
      unverifiedClaims: List<String>.from(response['unverifiedClaims'] ?? []),
      additionalData: response['additionalData'] as Map<String, dynamic>?,
      analyzedAt: DateTime.now(),
      userId: userId,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'inputText': inputText,
      'trustScore': trustScore,
      'factCheckResult': factCheckResult,
      'biasAnalysis': biasAnalysis,
      'biasScore': biasScore,
      'sourceReliability': sourceReliability,
      'aiExplanation': aiExplanation,
      'trustedSources': trustedSources,
      'contradictingSources': contradictingSources,
      'keyFacts': keyFacts,
      'sentimentScore': sentimentScore,
      'manipulationTechniques': manipulationTechniques,
      'verifiedClaims': verifiedClaims,
      'unverifiedClaims': unverifiedClaims,
      'additionalData': additionalData,
      'analyzedAt': Timestamp.fromDate(analyzedAt),
      'userId': userId,
    };
  }

  /// Get the fact-check result label
  String get factCheckLabel {
    switch (factCheckResult) {
      case 'true':
        return 'True';
      case 'false':
        return 'False';
      case 'partially_true':
        return 'Partially True';
      case 'misleading':
        return 'Misleading';
      case 'satire':
        return 'Satire';
      default:
        return 'Unverified';
    }
  }

  /// Whether the content is likely factual
  bool get isLikelyTrue => trustScore >= 60 && factCheckResult == 'true';

  /// Whether the content is likely fake
  bool get isLikelyFake => trustScore < 40 || factCheckResult == 'false';
}
