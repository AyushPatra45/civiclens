import '../features/politicians/data/models/politician_model.dart';
import 'api_service.dart';

/// Free Wikipedia API service to fetch politician profiles dynamically
class WikipediaService {
  final ApiService _apiService;

  WikipediaService(this._apiService);

  static const String _baseUrl = 'https://en.wikipedia.org/w/api.php';

  /// Search Wikipedia for Indian politicians matching a query
  Future<List<Map<String, String>>> searchPoliticians(String query) async {
    try {
      final response = await _apiService.get(
        _baseUrl,
        queryParameters: {
          'action': 'query',
          'list': 'search',
          'srsearch': '$query Indian politician',
          'srlimit': '10',
          'format': 'json',
          'origin': '*',
        },
      );

      final results = response.data['query']?['search'] as List<dynamic>? ?? [];
      return results.map((r) => <String, String>{
        'title': r['title']?.toString() ?? '',
        'snippet': _stripHtml(r['snippet']?.toString() ?? ''),
        'pageId': r['pageid']?.toString() ?? '',
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Fetch a politician's Wikipedia summary + extract
  Future<Map<String, dynamic>?> getPoliticianSummary(String name) async {
    try {
      final response = await _apiService.get(
        'https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(name)}',
        queryParameters: {},
      );

      if (response.statusCode == 200) {
        return {
          'title': response.data['title'] ?? name,
          'extract': response.data['extract'] ?? '',
          'description': response.data['description'] ?? '',
          'thumbnail': response.data['thumbnail']?['source'],
          'pageUrl': response.data['content_urls']?['desktop']?['page'] ?? '',
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Build a basic PoliticianModel from Wikipedia data + AI enrichment
  PoliticianModel buildFromWikiData(String id, Map<String, dynamic> wikiData, Map<String, dynamic>? aiData) {
    final name = wikiData['title'] ?? 'Unknown';
    final desc = wikiData['description'] ?? '';
    final extract = wikiData['extract'] ?? '';

    // Try to parse basic info from description/extract
    String party = aiData?['party'] ?? _extractField(desc, extract, ['BJP', 'INC', 'Congress', 'TMC', 'AAP', 'NCP', 'SP', 'BSP', 'JDU', 'DMK', 'AIADMK', 'BJD', 'TDP', 'YSR', 'YSRCP', 'RJD', 'JMM', 'Shiv Sena', 'CPI', 'CPM']);
    String state = aiData?['state'] ?? '';
    String constituency = aiData?['constituency'] ?? '';

    return PoliticianModel(
      id: 'wiki_$id',
      name: name,
      party: party,
      state: state,
      constituency: constituency,
      photoUrl: wikiData['thumbnail'],
      education: aiData?['education'],
      gender: aiData?['gender'],
      age: aiData?['age'] is int ? aiData!['age'] : null,
      criminalCases: aiData?['criminalCases'] ?? 0,
      assets: (aiData?['assets'] as num?)?.toDouble() ?? 0,
      liabilities: (aiData?['liabilities'] as num?)?.toDouble() ?? 0,
      attendancePercentage: (aiData?['attendancePercentage'] as num?)?.toDouble() ?? 0,
      questionsAsked: aiData?['questionsAsked'] ?? 0,
      debatesParticipated: aiData?['debatesParticipated'] ?? 0,
      billsIntroduced: aiData?['billsIntroduced'] ?? 0,
      questionDetails: _castListOfMaps(aiData?['questionDetails']),
      debateDetails: _castListOfMaps(aiData?['debateDetails']),
      criminalCaseDetails: _castListOfMaps(aiData?['criminalCaseDetails']),
      attendanceDetails: _castListOfMaps(aiData?['attendanceDetails']),
      electionHistory: _castListOfMaps(aiData?['electionHistory']),
      publicPromises: _castStringList(aiData?['publicPromises']),
      achievements: _castStringList(aiData?['achievements']),
      twitterHandle: aiData?['twitterHandle'],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  String _extractField(String desc, String extract, List<String> keywords) {
    final combined = '$desc $extract';
    for (final kw in keywords) {
      if (combined.contains(kw)) return kw;
    }
    return 'Independent';
  }

  String _stripHtml(String html) => html.replaceAll(RegExp(r'<[^>]*>'), '');

  List<Map<String, dynamic>> _castListOfMaps(dynamic data) {
    if (data is List) {
      return data.map((e) => e is Map<String, dynamic> ? e : <String, dynamic>{}).toList();
    }
    return [];
  }

  List<String> _castStringList(dynamic data) {
    if (data is List) return data.map((e) => e.toString()).toList();
    return [];
  }
}
