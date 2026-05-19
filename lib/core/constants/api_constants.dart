/// API endpoint constants for CivicLens
class ApiConstants {
  ApiConstants._();

  // NewsAPI
  static const String newsApiBaseUrl = 'https://newsapi.org/v2';
  static const String newsTopHeadlines = '$newsApiBaseUrl/top-headlines';
  static const String newsEverything = '$newsApiBaseUrl/everything';

  // Gemini AI
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';
  static const String geminiGenerateContent =
      '$geminiBaseUrl/models/gemini-2.0-flash:generateContent';

  // OpenRouter (Free AI models via OpenAI-compatible API)
  static const String openRouterBaseUrl = 'https://openrouter.ai/api/v1';
  static const String openRouterChat = '$openRouterBaseUrl/chat/completions';
  // Using free models — no billing needed
  static const String openRouterModel = 'google/gemma-3-27b-it:free';

  // OpenAI (Fallback)
  static const String openAiBaseUrl = 'https://api.openai.com/v1';
  static const String openAiChatCompletions = '$openAiBaseUrl/chat/completions';

  // Wikipedia (Free, no key)
  static const String wikipediaApiUrl = 'https://en.wikipedia.org/w/api.php';
  static const String wikipediaSummaryUrl = 'https://en.wikipedia.org/api/rest_v1/page/summary';

  // Request Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
