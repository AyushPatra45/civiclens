import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../core/constants/api_constants.dart';
import '../features/home/data/models/news_model.dart';
import 'api_service.dart';

/// Service to fetch political news from NewsAPI
class NewsApiService {
  final ApiService _apiService;

  NewsApiService(this._apiService);

  /// Get API key from environment
  String get _apiKey => dotenv.env['NEWS_API_KEY'] ?? '';

  /// Category-specific search queries for rich, relevant Indian news
  static const Map<String, String> _categoryQueries = {
    'All': 'India news politics economy',
    'Politics': 'India politics parliament BJP Congress election',
    'Economy': 'India economy GDP budget finance RBI market',
    'Defense': 'India defense military army navy air force ISRO',
    'Education': 'India education school university CBSE IIT NEP',
    'Healthcare': 'India health hospital AIIMS medical vaccine',
    'Environment': 'India environment climate pollution green energy',
    'Technology': 'India technology startup IT digital innovation',
    'Foreign Affairs': 'India foreign affairs diplomacy G20 UN bilateral',
    'Social Issues': 'India social welfare poverty reservation women rights',
  };

  /// Fetch Indian news headlines by category
  Future<List<NewsModel>> getTopHeadlines({
    String country = 'in',
    String? category,
    int page = 1,
    int pageSize = 40,
  }) async {
    try {
      if (_apiKey.isEmpty || _apiKey == 'your_news_api_key_here') {
        await Future.delayed(const Duration(milliseconds: 800));
        return _getMockNews(category: category);
      }

      // Use the /everything endpoint with category-specific queries
      final searchQuery = _categoryQueries[category] ?? _categoryQueries['All']!;

      final response = await _apiService.get(
        ApiConstants.newsEverything,
        queryParameters: {
          'q': searchQuery,
          'language': 'en',
          'sortBy': 'publishedAt',
          'page': page,
          'pageSize': pageSize,
          'apiKey': _apiKey,
        },
      );

      if (response.data['status'] == 'error') {
        throw Exception(response.data['message'] ?? 'NewsAPI Error');
      }

      final articles = response.data['articles'] as List<dynamic>? ?? [];
      return articles
          .map((json) => NewsModel.fromNewsApi(
                json as Map<String, dynamic>,
                hintCategory: category,
              ))
          .where((news) => news.title.isNotEmpty && news.title != '[Removed]')
          .toList();
    } catch (e) {
      // Fallback to rich mock data
      return _getMockNews(category: category);
    }
  }

  /// Search for political news
  Future<List<NewsModel>> searchNews({
    required String query,
    String? sortBy,
    int page = 1,
    int pageSize = 40,
  }) async {
    try {
      if (_apiKey.isEmpty || _apiKey == 'your_news_api_key_here') {
        await Future.delayed(const Duration(milliseconds: 800));
        return _getMockNews();
      }

      final response = await _apiService.get(
        ApiConstants.newsEverything,
        queryParameters: {
          'q': '$query India',
          'language': 'en',
          'sortBy': sortBy ?? 'publishedAt',
          'page': page,
          'pageSize': pageSize,
          'apiKey': _apiKey,
        },
      );

      if (response.data['status'] == 'error') {
        throw Exception(response.data['message'] ?? 'NewsAPI Error');
      }

      final articles = response.data['articles'] as List<dynamic>? ?? [];
      return articles
          .map((json) => NewsModel.fromNewsApi(json as Map<String, dynamic>))
          .where((news) => news.title.isNotEmpty && news.title != '[Removed]')
          .toList();
    } catch (e) {
      return _getMockNews();
    }
  }

  /// Fetch news by category
  Future<List<NewsModel>> getNewsByCategory(String category) async {
    return getTopHeadlines(category: category);
  }

  /// Rich mock news dataset covering all categories
  List<NewsModel> _getMockNews({String? category}) {
    final allNews = [
      NewsModel(
        id: 'mock_1',
        title: 'Parliament Passes Landmark Digital Data Protection Bill',
        description: 'The Lok Sabha passed the Digital Personal Data Protection Bill with overwhelming majority, establishing new framework for citizen data rights.',
        content: 'The Lok Sabha today passed the Digital Personal Data Protection Bill, 2026, with an overwhelming majority of 385-12 votes. The legislation establishes a comprehensive framework for protecting citizens\' personal data in the digital age. Key provisions include mandatory consent for data collection, the right to data erasure, restrictions on cross-border data transfers, and the establishment of a Data Protection Board of India. IT Minister Ashwini Vaishnaw called it "a watershed moment for Digital India." Opposition members, while supporting the bill in principle, raised concerns about government exemptions and the independence of the regulatory body. The bill now moves to the Rajya Sabha for approval.',
        sourceUrl: 'https://timesofindia.indiatimes.com',
        imageUrl: 'https://images.unsplash.com/photo-1541872703-74c5e44368f9?q=80&w=1200&auto=format&fit=crop',
        source: 'Times of India',
        author: 'Political Bureau',
        publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
        createdAt: DateTime.now(),
        category: 'Politics',
        isFake: false,
        isVerified: true,
        trustScore: 92,
        factCheckSummary: 'Verified through official Lok Sabha proceedings and Ministry press release.',
      ),
      NewsModel(
        id: 'mock_2',
        title: 'RBI Holds Repo Rate Steady at 6.5%, Signals Growth Focus',
        description: 'The Reserve Bank of India maintained its key lending rate, citing stable inflation and prioritizing GDP growth momentum.',
        content: 'The Reserve Bank of India\'s Monetary Policy Committee (MPC) today unanimously decided to keep the repo rate unchanged at 6.5% for the eighth consecutive meeting. Governor Shaktikanta Das emphasized that while retail inflation has moderated to 4.2%, the central bank remains vigilant about food price volatility driven by El Niño conditions. The RBI revised its GDP growth forecast upward to 7.2% for FY2027, reflecting robust domestic demand and manufacturing activity. Bond markets reacted positively, with the 10-year government bond yield falling 5 basis points to 7.10%. Economists expect the first rate cut to come in the October policy review.',
        sourceUrl: 'https://economictimes.indiatimes.com',
        imageUrl: 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?q=80&w=1200&auto=format&fit=crop',
        source: 'Economic Times',
        author: 'ET Economy Bureau',
        publishedAt: DateTime.now().subtract(const Duration(hours: 4)),
        createdAt: DateTime.now(),
        category: 'Economy',
        isFake: false,
        isVerified: true,
        trustScore: 95,
        factCheckSummary: 'Confirmed by official RBI press conference and monetary policy statement.',
      ),
      NewsModel(
        id: 'mock_3',
        title: 'ISRO Successfully Tests Reusable Launch Vehicle in Sriharikota',
        description: 'India\'s space agency completed the autonomous landing experiment of its Reusable Launch Vehicle technology demonstrator.',
        content: 'The Indian Space Research Organisation (ISRO) successfully completed the third and most complex Reusable Launch Vehicle (RLV) landing experiment at the Aeronautical Test Range in Chitradurga, Karnataka. The winged vehicle, dubbed Pushpak, was released from a Chinook helicopter at an altitude of 4.5 km and autonomously navigated to a precision landing on a runway. ISRO Chairman S. Somanath stated that this brings India closer to developing a fully reusable two-stage-to-orbit launch system, which could reduce satellite launch costs by up to 80%. The technology is critical for India\'s ambitious Gaganyaan human spaceflight program.',
        sourceUrl: 'https://ndtv.com',
        imageUrl: 'https://images.unsplash.com/photo-1516849841032-87cbac4d88f7?q=80&w=1200&auto=format&fit=crop',
        source: 'NDTV',
        author: 'Science Desk',
        publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
        createdAt: DateTime.now(),
        category: 'Defense',
        isFake: false,
        isVerified: true,
        trustScore: 96,
        factCheckSummary: 'Confirmed by official ISRO press release and live broadcast.',
      ),
      NewsModel(
        id: 'mock_4',
        title: 'NEP 2020 Implementation: 500 Universities Adopt Credit Framework',
        description: 'Over 500 universities across India have adopted the Academic Bank of Credits system under the National Education Policy.',
        content: 'The Ministry of Education announced that 500 universities have now formally adopted the Academic Bank of Credits (ABC) system, a cornerstone of the National Education Policy 2020. The ABC allows students to accumulate credits across institutions and creates flexible learning pathways. Education Minister Dharmendra Pradhan highlighted that 12 million students have already registered on the ABC portal. The ministry also unveiled plans for 50 new multidisciplinary education clusters and announced that all central universities will offer at least 30% of their courses in regional languages by 2028. Critics, however, point to the slow pace of faculty hiring and infrastructure development at state universities.',
        sourceUrl: 'https://indianexpress.com',
        imageUrl: 'https://images.unsplash.com/photo-1509062522246-3755977927d7?q=80&w=1200&auto=format&fit=crop',
        source: 'Indian Express',
        author: 'Ritika Chopra',
        publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
        createdAt: DateTime.now(),
        category: 'Education',
        isFake: false,
        isVerified: true,
        trustScore: 88,
        factCheckSummary: 'Verified through Ministry of Education press release.',
      ),
      NewsModel(
        id: 'mock_5',
        title: 'Ayushman Bharat Expands to Cover All Citizens Above 70',
        description: 'The government expands its flagship health insurance scheme to provide free coverage for all senior citizens regardless of income.',
        content: 'Prime Minister Narendra Modi announced a major expansion of the Ayushman Bharat Pradhan Mantri Jan Arogya Yojana (AB-PMJAY), extending free health insurance coverage of ₹5 lakh per family to all citizens aged 70 and above, regardless of their income level. This expansion is expected to benefit an additional 60 million senior citizens. Health Minister J.P. Nadda stated that the scheme already covers 550 million beneficiaries and has facilitated 80 million free hospital treatments since its launch. The Indian Medical Association welcomed the move but called for simultaneous investment in public hospital infrastructure to handle the increased patient load.',
        sourceUrl: 'https://hindustantimes.com',
        imageUrl: 'https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?q=80&w=1200&auto=format&fit=crop',
        source: 'Hindustan Times',
        author: 'HT Health Desk',
        publishedAt: DateTime.now().subtract(const Duration(hours: 10)),
        createdAt: DateTime.now(),
        category: 'Healthcare',
        isFake: false,
        isVerified: true,
        trustScore: 91,
        factCheckSummary: 'Confirmed by PM Office press release and PMJAY portal data.',
      ),
      NewsModel(
        id: 'mock_6',
        title: 'India Achieves Record 200 GW Renewable Energy Capacity',
        description: 'India crosses the 200 GW milestone in installed renewable energy capacity, becoming the world\'s third largest clean energy producer.',
        content: 'India has crossed the historic milestone of 200 GW of installed renewable energy capacity, making it the third largest clean energy producer globally after China and the United States. Solar energy accounts for 120 GW of this capacity, followed by wind at 50 GW, and the remainder from hydro, biomass, and other sources. Union Minister for New and Renewable Energy R.K. Singh announced that India is now on track to meet its COP26 pledge of 500 GW non-fossil fuel capacity by 2030. The achievement was driven by declining solar panel costs, favorable policy frameworks, and massive investments from both domestic and international players including Adani Green, Tata Power, and ReNew Energy.',
        sourceUrl: 'https://livemint.com',
        imageUrl: 'https://images.unsplash.com/photo-1509391366360-2e959784a276?q=80&w=1200&auto=format&fit=crop',
        source: 'Mint',
        author: 'Energy Bureau',
        publishedAt: DateTime.now().subtract(const Duration(hours: 14)),
        createdAt: DateTime.now(),
        category: 'Environment',
        isFake: false,
        isVerified: true,
        trustScore: 90,
        factCheckSummary: 'Verified through MNRE official data and IREDA reports.',
      ),
      NewsModel(
        id: 'mock_7',
        title: 'India Stack Goes Global: 12 Countries Adopt UPI-Like Systems',
        description: 'India\'s digital public infrastructure model is being replicated worldwide, with 12 countries now implementing UPI-based payment systems.',
        content: 'India\'s Unified Payments Interface (UPI) technology has now been adopted or is being implemented in 12 countries including Singapore, UAE, France, Sri Lanka, Nepal, Bhutan, Mauritius, and several African nations. NPCI International CEO Ritesh Shukti announced that cross-border UPI transactions have grown 400% year-on-year, reaching ₹5,000 crore monthly. The World Bank has formally recommended India Stack — comprising Aadhaar, UPI, and DigiLocker — as a model for developing nations seeking to build inclusive digital infrastructure. MeitY Secretary S. Krishnan stated that India is also in advanced discussions with Brazil, Japan, and the EU for interoperable payment corridors.',
        sourceUrl: 'https://business-standard.com',
        imageUrl: 'https://images.unsplash.com/photo-1563013544-824ae1b704d3?q=80&w=1200&auto=format&fit=crop',
        source: 'Business Standard',
        author: 'Tech Bureau',
        publishedAt: DateTime.now().subtract(const Duration(hours: 16)),
        createdAt: DateTime.now(),
        category: 'Technology',
        isFake: false,
        isVerified: true,
        trustScore: 87,
        factCheckSummary: 'Confirmed by NPCI International press release and World Bank reports.',
      ),
      NewsModel(
        id: 'mock_8',
        title: 'PM Modi Holds Bilateral Talks with 15 World Leaders at G20 Summit',
        description: 'India\'s diplomatic outreach continues as PM Modi conducts marathon bilateral meetings on the sidelines of the G20.',
        content: 'Prime Minister Narendra Modi held bilateral meetings with 15 world leaders on the sidelines of the G20 Summit, covering topics ranging from trade partnerships and climate finance to counter-terrorism cooperation and technology transfer. Key meetings included discussions with US President on semiconductor supply chain collaboration, with the French President on defense co-production, and with the Japanese PM on high-speed rail expansion. External Affairs Minister S. Jaishankar described it as "India\'s most productive multilateral engagement ever." The meetings also advanced India\'s bid for a permanent UN Security Council seat, with 8 of the 15 leaders expressing explicit support.',
        sourceUrl: 'https://thehindu.com',
        imageUrl: 'https://images.unsplash.com/photo-1529107386315-e1a2ed48a620?q=80&w=1200&auto=format&fit=crop',
        source: 'The Hindu',
        author: 'Diplomatic Correspondent',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)),
        createdAt: DateTime.now(),
        category: 'Foreign Affairs',
        isFake: false,
        isVerified: true,
        trustScore: 93,
        factCheckSummary: 'Verified through MEA press releases and joint communiqués.',
      ),
      NewsModel(
        id: 'mock_9',
        title: 'Supreme Court Orders Nationwide Caste Census Within 18 Months',
        description: 'A landmark ruling mandates a comprehensive socio-economic caste census, which could reshape reservation policies across India.',
        content: 'The Supreme Court of India today delivered a historic judgment directing the central government to conduct a comprehensive socio-economic and caste census across all states within 18 months. A five-judge Constitutional bench, led by the Chief Justice of India, held that accurate caste data is essential for evidence-based policy-making and equitable distribution of public resources. The ruling comes after years of demands from OBC, SC, and ST communities for updated caste enumeration. The government has been directed to constitute an expert commission within 60 days to design the census methodology. Political reactions are sharply divided, with opposition parties hailing it as a victory for social justice, while ruling party allies express concerns about social fragmentation.',
        sourceUrl: 'https://ndtv.com',
        imageUrl: 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?q=80&w=1200&auto=format&fit=crop',
        source: 'NDTV',
        author: 'Legal Correspondent',
        publishedAt: DateTime.now().subtract(const Duration(hours: 3)),
        createdAt: DateTime.now(),
        category: 'Social Issues',
        isFake: false,
        isVerified: true,
        trustScore: 94,
        factCheckSummary: 'Verified through Supreme Court case records and official judgment copy.',
      ),
      NewsModel(
        id: 'mock_10',
        title: 'Claim: Government Plans to Abolish Income Tax for Everyone',
        description: 'A viral WhatsApp message claims the Finance Ministry will eliminate income tax for all citizens starting next fiscal year.',
        content: 'A viral message circulating on WhatsApp and social media claims that the Finance Ministry has decided to completely abolish income tax for all Indian citizens starting April 2027. The message, attributed to an unnamed "senior finance ministry official," claims this is part of a radical tax reform to boost consumption. However, this claim is FALSE. The Finance Ministry has officially denied any such proposal. Revenue Secretary Sanjay Malhotra stated: "There is no proposal under consideration to abolish income tax. These are baseless rumors." India\'s income tax collection reached a record ₹19.6 lakh crore in FY2026, making it a critical revenue source. Tax experts note that abolishing income tax would create a fiscal deficit of over 8% of GDP, which would be economically catastrophic.',
        sourceUrl: 'https://altnews.in',
        imageUrl: 'https://images.unsplash.com/photo-1614064641913-6b71a2eaa442?q=80&w=1200&auto=format&fit=crop',
        source: 'Alt News (Fact Check)',
        author: 'Fact Check Team',
        publishedAt: DateTime.now().subtract(const Duration(hours: 18)),
        createdAt: DateTime.now(),
        category: 'Economy',
        isFake: true,
        isVerified: false,
        trustScore: 8,
        factCheckSummary: 'FAKE: Officially denied by Finance Ministry. No such proposal exists. Similar hoaxes have circulated before budget sessions.',
      ),
      NewsModel(
        id: 'mock_11',
        title: 'Indian Navy Commissions INS Arighat, Second Nuclear Submarine',
        description: 'India strengthens its nuclear triad with the commissioning of its second indigenously built nuclear-powered ballistic missile submarine.',
        content: 'The Indian Navy today commissioned INS Arighat, the second Arihant-class nuclear-powered ballistic missile submarine (SSBN), at the naval dockyard in Visakhapatnam. Defence Minister Rajnath Singh presided over the ceremony and called it "a proud moment for India\'s strategic deterrence capability." INS Arighat is armed with K-15 Sagarika submarine-launched ballistic missiles with a range of 750 km. The submarine was designed by the Submarine Design Group of the Directorate of Naval Design and built by the Ship Building Centre, Visakhapatnam, under the Advanced Technology Vessel (ATV) project. The commissioning strengthens India\'s nuclear triad capability alongside the Agni series of land-based missiles and fighter aircraft-delivered nuclear weapons.',
        sourceUrl: 'https://thehindu.com',
        imageUrl: 'https://images.unsplash.com/photo-1579273166152-d725a4e2b755?q=80&w=1200&auto=format&fit=crop',
        source: 'The Hindu',
        author: 'Defence Correspondent',
        publishedAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
        createdAt: DateTime.now(),
        category: 'Defense',
        isFake: false,
        isVerified: true,
        trustScore: 97,
        factCheckSummary: 'Confirmed by Ministry of Defence official press release and live broadcast.',
      ),
      NewsModel(
        id: 'mock_12',
        title: 'Claim: 5G Towers Cause Cancer, Government Hiding Evidence',
        description: 'Multiple social media posts allege that 5G towers installed across Indian cities are causing a spike in cancer cases.',
        content: 'Viral social media posts claim that 5G telecom towers are responsible for a surge in cancer cases in major Indian cities, alleging a government cover-up. The posts cite "leaked DoT documents" and claim that radiation from 5G towers is 100 times more harmful than 4G. This claim is FALSE. The World Health Organization (WHO), the Indian Council of Medical Research (ICMR), and the Department of Telecommunications (DoT) have all confirmed that 5G radiofrequency radiation is non-ionizing and does not cause cancer. DoT has mandated that all telecom towers must comply with emission standards that are 10 times stricter than international ICNIRP guidelines. The claimed "leaked documents" have been traced to a satirical website.',
        sourceUrl: 'https://boomlive.in',
        imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85f82e?q=80&w=1200&auto=format&fit=crop',
        source: 'Boom Live (Fact Check)',
        author: 'Fact Check Desk',
        publishedAt: DateTime.now().subtract(const Duration(hours: 20)),
        createdAt: DateTime.now(),
        category: 'Technology',
        isFake: true,
        isVerified: false,
        trustScore: 5,
        factCheckSummary: 'FAKE: Debunked by WHO, ICMR, and DoT. 5G uses non-ionizing radiation with no proven link to cancer.',
      ),
    ];

    if (category != null && category != 'All') {
      return allNews.where((n) => n.category == category).toList();
    }
    return allNews;
  }
}
