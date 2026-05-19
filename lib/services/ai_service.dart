import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../core/constants/api_constants.dart';
import '../features/verification/data/models/verification_result.dart';
import '../features/home/data/models/news_model.dart';
import '../features/politicians/data/models/politician_model.dart';
import 'api_service.dart';
import 'dart:math';

/// AI-powered fact-checking and analysis service
/// Primary: OpenRouter (free models) | Fallback: Gemini
class AiService {
  final ApiService _apiService;

  AiService(this._apiService);

  String get _openRouterKey => dotenv.env['OPENROUTER_API_KEY'] ?? '';
  String get _geminiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  // ─── Core AI Call (OpenRouter primary, Gemini fallback) ───

  Future<String> _callAI(String prompt, {bool jsonMode = false}) async {
    // Try OpenRouter first (free, no quota issues)
    if (_openRouterKey.isNotEmpty) {
      try {
        return await _callOpenRouter(prompt, jsonMode: jsonMode);
      } catch (e) {
        // Fall through to Gemini
      }
    }

    // Fallback to Gemini
    if (_geminiKey.isNotEmpty) {
      try {
        return await _callGemini(prompt, jsonMode: jsonMode);
      } catch (e) {
        throw Exception('Both AI providers failed: $e');
      }
    }

    throw Exception('No AI API keys configured. Add OPENROUTER_API_KEY or GEMINI_API_KEY to .env');
  }

  Future<String> _callOpenRouter(String prompt, {bool jsonMode = false}) async {
    final response = await _apiService.post(
      ApiConstants.openRouterChat,
      data: {
        'model': ApiConstants.openRouterModel,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        if (jsonMode) 'response_format': {'type': 'json_object'},
        'max_tokens': 3000,
        'temperature': 0.2,
      },
      headers: {
        'Authorization': 'Bearer $_openRouterKey',
        'HTTP-Referer': 'https://civiclens.app',
        'X-Title': 'CivicLens',
      },
    );

    final choices = response.data['choices'] as List<dynamic>?;
    if (choices != null && choices.isNotEmpty) {
      return choices[0]['message']?['content']?.toString() ?? '';
    }
    throw Exception('Empty OpenRouter response');
  }

  Future<String> _callGemini(String prompt, {bool jsonMode = false}) async {
    final response = await _withRetry(() => _apiService.post(
      '${ApiConstants.geminiGenerateContent}?key=$_geminiKey',
      data: {
        'contents': [{'parts': [{'text': prompt}]}],
        'generationConfig': {
          'temperature': 0.2,
          'topP': 0.8,
          'topK': 40,
          'maxOutputTokens': 3000,
          if (jsonMode) 'responseMimeType': 'application/json',
        },
      },
    ));

    return response.data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
  }

  Future<dynamic> _withRetry(Future<dynamic> Function() action, {int maxRetries = 2}) async {
    int retryCount = 0;
    while (true) {
      try {
        return await action();
      } catch (e) {
        if (retryCount >= maxRetries) rethrow;
        retryCount++;
        final delay = Duration(milliseconds: 2000 * pow(2, retryCount - 1).toInt());
        await Future.delayed(delay);
      }
    }
  }

  // ─── Fact-Check Verification ───

  Future<VerificationResult> verifyNews(String inputText, {String? userId}) async {
    try {
      final prompt = _buildVerificationPrompt(inputText);
      final text = await _callAI(prompt, jsonMode: true);
      
      // Try to parse JSON from the response
      String jsonText = text.trim();
      // Extract JSON if wrapped in markdown code blocks
      final jsonMatch = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```').firstMatch(jsonText);
      if (jsonMatch != null) {
        jsonText = jsonMatch.group(1)!;
      }
      
      final parsed = json.decode(jsonText) as Map<String, dynamic>;
      return VerificationResult.fromAiResponse(inputText, parsed, userId: userId);
    } catch (e) {
      String errorMsg = '$e';
      if (errorMsg.contains('429') || errorMsg.contains('quota') || errorMsg.contains('RESOURCE_EXHAUSTED')) {
        errorMsg = 'API quota exceeded. Please wait and try again.';
      }
      return VerificationResult(
        id: '',
        inputText: inputText,
        trustScore: 50,
        factCheckResult: 'unverified',
        biasAnalysis: 'Unable to analyze bias at this time.',
        sourceReliability: 'Unknown',
        aiExplanation: 'AI analysis temporarily unavailable. $errorMsg',
        analyzedAt: DateTime.now(),
        userId: userId,
      );
    }
  }

  /// Comprehensive analysis of a full news article
  Future<VerificationResult> analyzeNewsArticle(NewsModel news) async {
    final combinedText = "Title: ${news.title}\nSource: ${news.source}\nDescription: ${news.description}\nContent: ${news.content}";
    return verifyNews(combinedText);
  }

  /// Quick check if a headline is fake news
  Future<bool> detectFakeNews(String headline) async {
    try {
      final result = await verifyNews(headline);
      return result.isLikelyFake;
    } catch (_) {
      return false;
    }
  }

  // ─── Politician AI Enrichment ───

  /// Generate a structured politician profile from Wikipedia data using AI
  Future<Map<String, dynamic>?> generatePoliticianProfile(String name, String wikiExtract) async {
    try {
      final prompt = '''
You are a political research assistant specializing in Indian politics. Based on the following Wikipedia information about the Indian politician "$name", generate a structured JSON profile.

WIKIPEDIA DATA:
$wikiExtract

Generate a JSON response with these fields (use real publicly known data, do NOT fabricate):
{
  "party": "Political party name",
  "state": "State they represent",
  "constituency": "Their constituency",
  "education": "Educational background",
  "gender": "Male/Female",
  "age": null or number,
  "criminalCases": 0,
  "assets": 0,
  "liabilities": 0,
  "attendancePercentage": 0,
  "questionsAsked": 0,
  "debatesParticipated": 0,
  "billsIntroduced": 0,
  "twitterHandle": "@handle or null",
  "electionHistory": [{"year": "2024", "constituency": "...", "result": "Won/Lost"}],
  "achievements": ["Achievement 1", "Achievement 2"],
  "publicPromises": ["Promise text | Status | Date"],
  "criminalCaseDetails": [{"description": "...", "court": "...", "status": "Pending", "year": "..."}],
  "questionDetails": [{"date": "...", "topic": "...", "session": "..."}],
  "debateDetails": [{"date": "...", "topic": "...", "summary": "..."}]
}

IMPORTANT: Only include factual, publicly available information. If you don't know something, use 0 or empty arrays. Do NOT make up data.
Respond with ONLY the JSON, no markdown or extra text.
''';

      final text = await _callAI(prompt, jsonMode: false);
      
      // Extract JSON from response
      String jsonText = text.trim();
      final jsonMatch = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```').firstMatch(jsonText);
      if (jsonMatch != null) {
        jsonText = jsonMatch.group(1)!;
      }
      // Find the first { and last }
      final start = jsonText.indexOf('{');
      final end = jsonText.lastIndexOf('}');
      if (start >= 0 && end > start) {
        jsonText = jsonText.substring(start, end + 1);
      }

      return json.decode(jsonText) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Generate insights for a politician's track record
  Future<String> getPoliticianInsight(PoliticianModel politician) async {
    try {
      final prompt = '''
Provide a brief, objective, and neutral summary of the political career and performance of the Indian politician:
Name: ${politician.name}
Party: ${politician.party}
Constituency: ${politician.constituency}, ${politician.state}

Focus on factual public information, major legislative achievements, or controversies. Keep it around 3-4 sentences.
Respond with ONLY the summary text, no JSON.
''';
      return await _callAI(prompt);
    } catch (e) {
      return 'Unable to generate insight at this time.';
    }
  }

  /// Generate a neutral summary of a news article
  Future<String> generateSummary(String articleContent) async {
    try {
      final prompt = '''
Provide a neutral, unbiased summary of the following news article in 3-4 sentences.
Focus on the key facts without any political bias or editorial opinion.

Article:
$articleContent

Respond with ONLY the summary text, no JSON formatting.
''';
      return await _callAI(prompt);
    } catch (e) {
      return 'Unable to generate summary at this time.';
    }
  }

  // ─── Prompt Builder ───

  String _buildVerificationPrompt(String inputText) {
    return '''
You are an expert fact-checker and media analyst specializing in Indian politics and news verification.
Analyze the following news text and provide a detailed verification report.

NEWS TEXT TO VERIFY:
"$inputText"

Respond in the following JSON format ONLY (no markdown, no extra text):
{
  "trustScore": <number 0-100>,
  "factCheckResult": "<one of: true, false, partially_true, misleading, satire, unverified>",
  "biasAnalysis": "<detailed bias analysis in 2-3 sentences>",
  "biasScore": <number -1.0 to 1.0>,
  "sentimentScore": <number -1.0 to 1.0>,
  "sourceReliability": "<one of: Highly Reliable, Reliable, Moderately Reliable, Unreliable, Unknown>",
  "aiExplanation": "<detailed 3-5 sentence explanation of the fact-check findings>",
  "keyFacts": ["<list of extracted key facts>"],
  "manipulationTechniques": ["<list of any detected propaganda>"],
  "verifiedClaims": ["<claims that can be verified as true>"],
  "unverifiedClaims": ["<claims that cannot be verified>"],
  "trustedSources": ["<2-3 trusted sources>"],
  "contradictingSources": ["<contradicting sources>"]
}

Be objective, evidence-based, and consider Indian political context.
''';
  }
}
