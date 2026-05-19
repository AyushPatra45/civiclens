import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../services/wikipedia_service.dart';
import '../../../../services/ai_service.dart';

import '../models/politician_model.dart';

/// Repository handling politician data operations
/// Combines local hardcoded data + dynamic Wikipedia/AI search
class PoliticianRepository {
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final WikipediaService? _wikiService;
  final AiService? _aiService;

  // Cache for dynamically fetched politicians
  final Map<String, PoliticianModel> _dynamicCache = {};

  PoliticianRepository({WikipediaService? wikiService, AiService? aiService})
      : _wikiService = wikiService,
        _aiService = aiService;

  /// Fetch all politicians with optional filters
  Future<List<PoliticianModel>> getPoliticians({
    String? state,
    String? party,
    int limit = 50,
    DocumentSnapshot? startAfter,
  }) async {
    var politicians = _getIndianPoliticians();
    // Include any cached dynamic politicians
    politicians.addAll(_dynamicCache.values.where((p) => !politicians.any((lp) => lp.id == p.id)));
    
    if (state != null && state.isNotEmpty) {
      politicians = politicians.where((p) => p.state == state).toList();
    }
    if (party != null && party.isNotEmpty) {
      politicians = politicians.where((p) => p.party == party).toList();
    }
    
    return politicians.take(limit).toList();
  }

  /// Get a single politician by ID
  Future<PoliticianModel?> getPoliticianById(String id) async {
    // Check dynamic cache
    if (_dynamicCache.containsKey(id)) return _dynamicCache[id];

    // Check built-in data first
    try {
      return _getIndianPoliticians().firstWhere((p) => p.id == id);
    } catch (_) {
      // Not in built-in data, try Firestore
    }

    try {
      final doc = await _firestore
          .collection(AppConstants.politiciansCollection)
          .doc(id)
          .get();
      if (doc.exists) {
        return PoliticianModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Search politicians — local first, then Wikipedia + AI if needed
  Future<List<PoliticianModel>> searchPoliticians(String query) async {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return [];

    // 1. Search local hardcoded data
    final localResults = _getIndianPoliticians()
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.party.toLowerCase().contains(q) ||
            p.state.toLowerCase().contains(q) ||
            p.constituency.toLowerCase().contains(q))
        .toList();

    // 2. Include cached dynamic results
    final cachedResults = _dynamicCache.values
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.party.toLowerCase().contains(q) ||
            p.state.toLowerCase().contains(q))
        .toList();

    final combined = [...localResults];
    for (final cr in cachedResults) {
      if (!combined.any((p) => p.id == cr.id)) combined.add(cr);
    }

    // 3. If fewer than 3 results, search Wikipedia for more
    if (combined.length < 3 && _wikiService != null) {
      try {
        final wikiResults = await _wikiService!.searchPoliticians(query);
        for (final wr in wikiResults) {
          final title = wr['title'] ?? '';
          final pageId = wr['pageId'] ?? '';
          if (title.isEmpty) continue;

          // Skip if already in results
          if (combined.any((p) => p.name.toLowerCase() == title.toLowerCase())) continue;

          // Fetch Wikipedia summary
          final summary = await _wikiService!.getPoliticianSummary(title);
          if (summary == null) continue;

          // Use AI to enrich the data (if available)
          Map<String, dynamic>? aiData;
          if (_aiService != null) {
            aiData = await _aiService!.generatePoliticianProfile(title, summary['extract'] ?? '');
          }

          // Build politician model
          final politician = _wikiService!.buildFromWikiData(pageId, summary, aiData);
          _dynamicCache[politician.id] = politician;
          combined.add(politician);
        }
      } catch (_) {
        // Wikipedia search failed, return what we have
      }
    }

    return combined;
  }


  /// Get saved politicians for a user
  Future<List<PoliticianModel>> getSavedPoliticians(
      List<String> politicianIds) async {
    if (politicianIds.isEmpty) return [];
    return _getIndianPoliticians()
        .where((p) => politicianIds.contains(p.id))
        .toList();
  }

  /// Add politician (admin)
  Future<String> addPolitician(PoliticianModel politician) async {
    final docRef = await _firestore
        .collection(AppConstants.politiciansCollection)
        .add(politician.toFirestore());
    return docRef.id;
  }

  /// Update politician (admin)
  Future<void> updatePolitician(
      String id, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _firestore
        .collection(AppConstants.politiciansCollection)
        .doc(id)
        .update(data);
  }

  /// Delete politician (admin - soft delete)
  Future<void> deletePolitician(String id) async {
    await _firestore
        .collection(AppConstants.politiciansCollection)
        .doc(id)
        .update({'isActive': false});
  }

  /// Comprehensive dataset of real Indian politicians
  List<PoliticianModel> _getIndianPoliticians() {
    return [
      PoliticianModel(
        id: 'pm_modi',
        name: 'Narendra Modi',
        party: 'BJP',
        state: 'Gujarat',
        constituency: 'Varanasi',
        photoUrl: 'https://images.unsplash.com/photo-1540910419892-4a36d2c3266c?q=80&w=600&auto=format&fit=crop',
        education: 'M.A. Political Science (Gujarat University, 1983)',
        gender: 'Male',
        age: 75,
        criminalCases: 0,
        assets: 32100000,
        liabilities: 0,
        attendancePercentage: 0,
        questionsAsked: 0,
        debatesParticipated: 0,
        billsIntroduced: 0,
        twitterHandle: '@naaboramodi',
        achievements: [
          'Launched Swachh Bharat Mission (Oct 2014) — transformed sanitation access',
          'Introduced GST — unified tax reform (July 2017)',
          'Digital India initiative — 900M+ internet users (2015–present)',
          'Launched Ayushman Bharat — 550M beneficiaries (Sep 2018)',
          'Hosted G20 Summit in New Delhi (Sep 2023)',
          'Chandrayaan-3 lunar south pole landing (Aug 2023)',
          'Inaugurated Ram Mandir in Ayodhya (Jan 2024)',
        ],
        publicPromises: [
          'Make India a \$5 trillion economy by 2025 | Partially Fulfilled | Announced 2019',
          'Housing for All by 2022 (PMAY) | Partially Fulfilled | Announced 2015',
          'Clean Ganga (Namami Gange) Mission | Partially Fulfilled | Announced 2014',
          'Double farmer income by 2022 | Unfulfilled | Announced 2016',
          'Bring back black money from abroad | Unfulfilled | Announced 2014',
          '2 crore jobs per year | Unfulfilled | Announced 2014',
          'Deposit ₹15 lakh in every account | Unfulfilled | Announced 2014',
          'Aadhaar-linked direct benefit transfers | Fulfilled | Announced 2014',
          'Digital payment revolution (UPI) | Fulfilled | Announced 2016',
        ],
        electionHistory: [
          {'year': '2024', 'constituency': 'Varanasi', 'result': 'Won'},
          {'year': '2019', 'constituency': 'Varanasi', 'result': 'Won'},
          {'year': '2014', 'constituency': 'Varanasi', 'result': 'Won'},
          {'year': '2014', 'constituency': 'Vadodara', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2001, 10, 7),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'rg_congress',
        name: 'Rahul Gandhi',
        party: 'INC',
        state: 'Kerala',
        constituency: 'Wayanad',
        photoUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=600&auto=format&fit=crop',
        education: 'M.Phil. Development Studies (Trinity College, Cambridge, 1995)',
        gender: 'Male',
        age: 55,
        criminalCases: 0,
        assets: 155000000,
        liabilities: 0,
        attendancePercentage: 72.0,
        questionsAsked: 2,
        debatesParticipated: 15,
        billsIntroduced: 0,
        twitterHandle: '@RahulGandhi',
        questionDetails: [
          {'topic': 'Unemployment crisis and job creation strategy', 'date': 'Feb 2024', 'session': 'Budget Session 2024'},
          {'topic': 'Adani Group investigations and regulatory oversight', 'date': 'Mar 2023', 'session': 'Budget Session 2023'},
        ],
        debateDetails: [
          {'topic': 'No-confidence motion against Modi govt', 'date': 'Aug 2023', 'summary': 'Spoke on Manipur violence and opposition to BJP policies'},
          {'topic': 'Union Budget 2024-25 discussion', 'date': 'Jul 2024', 'summary': 'Criticized budget for ignoring poor and middle class'},
          {'topic': 'Pegasus spyware surveillance debate', 'date': 'Jul 2021', 'summary': 'Demanded investigation into phone hacking allegations'},
          {'topic': 'Farm laws repeal discussion', 'date': 'Nov 2021', 'summary': 'Credited farmer protests for forcing repeal'},
          {'topic': 'CAA-NRC debate', 'date': 'Dec 2019', 'summary': 'Opposed Citizenship Amendment Act as unconstitutional'},
        ],
        achievements: [
          'Led Bharat Jodo Yatra — 4,000 km walk (Sep 2022 – Jan 2023)',
          'Led Bharat Jodo Nyay Yatra — 6,700 km (Jan – Mar 2024)',
          'Leader of Opposition in 18th Lok Sabha (June 2024)',
          'Campaigned for Right to Information Act (2005)',
          'MGNREGA expansion advocacy',
        ],
        publicPromises: [
          'NYAY — ₹72,000/year to poorest 5 crore families | Unfulfilled | Announced 2019',
          'Youth employment guarantee — fill 22 lakh vacancies | Pending | Announced 2024',
          'Farm loan waiver for farmers | Partially Fulfilled | Announced 2018',
          'Caste census and OBC reservation increase | Pending | Announced 2023',
          'Restore statehood to Jammu & Kashmir | Pending | Announced 2024',
        ],
        electionHistory: [
          {'year': '2024', 'constituency': 'Rae Bareli', 'result': 'Won'},
          {'year': '2024', 'constituency': 'Wayanad', 'result': 'Won'},
          {'year': '2019', 'constituency': 'Wayanad', 'result': 'Won'},
          {'year': '2019', 'constituency': 'Amethi', 'result': 'Lost'},
          {'year': '2014', 'constituency': 'Amethi', 'result': 'Won'},
          {'year': '2009', 'constituency': 'Amethi', 'result': 'Won'},
          {'year': '2004', 'constituency': 'Amethi', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2004, 5, 1),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'as_bjp',
        name: 'Amit Shah',
        party: 'BJP',
        state: 'Gujarat',
        constituency: 'Gandhinagar',
        photoUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?q=80&w=600&auto=format&fit=crop',
        education: 'B.Sc. Biochemistry (Gujarat University)',
        gender: 'Male',
        age: 59,
        criminalCases: 0,
        assets: 402300000,
        liabilities: 0,
        attendancePercentage: 65.0,
        questionsAsked: 0,
        debatesParticipated: 8,
        billsIntroduced: 3,
        twitterHandle: '@AmitShah',
        achievements: [
          'Abrogation of Article 370 in Jammu & Kashmir (Aug 2019)',
          'Passed Citizenship Amendment Act (Dec 2019)',
          'Established new Ministry of Cooperation (July 2021)',
          'BJP President — led party to historic 2014 & 2019 victories',
          'Reorganisation of J&K into two Union Territories (Oct 2019)',
        ],
        publicPromises: [
          'Zero tolerance for terrorism — surgical strikes | Fulfilled | Announced 2019',
          'NRC implementation nationwide | Pending | Announced 2019',
          'Wipe out infiltration from West Bengal | Partially Fulfilled | Announced 2019',
          'Make India drug-free by 2047 | Pending | Announced 2023',
        ],
        electionHistory: [
          {'year': '2024', 'constituency': 'Gandhinagar', 'result': 'Won'},
          {'year': '2019', 'constituency': 'Gandhinagar', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2019, 5, 30),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'mb_tmc',
        name: 'Mamata Banerjee',
        party: 'TMC',
        state: 'West Bengal',
        constituency: 'Bhawanipur',
        photoUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=600&auto=format&fit=crop',
        education: 'LL.B., M.A. Islamic History (Calcutta University)',
        gender: 'Female',
        age: 69,
        criminalCases: 0,
        assets: 30500000,
        liabilities: 0,
        attendancePercentage: 0,
        questionsAsked: 0,
        debatesParticipated: 0,
        billsIntroduced: 0,
        twitterHandle: '@MamataOfficial',
        achievements: [
          'Kanyashree scheme — UN award for girl education (2017)',
          'Defeated 34-year Left Front rule in West Bengal (2011)',
          'Duare Sarkar doorstep governance program (2020)',
          'Won third consecutive term as CM (2021)',
          'Free ration and Lakshmir Bhandar cash transfer scheme (2021)',
        ],
        publicPromises: [
          'Social welfare expansion (Lakshmir Bhandar) | Fulfilled | Announced 2021',
          'Opposition unity against BJP — INDIA alliance | Partially Fulfilled | Announced 2023',
          'Student credit card — ₹10 lakh interest-free loan | Fulfilled | Announced 2021',
          'Industrialization of Bengal | Pending | Announced 2011',
        ],
        electionHistory: [
          {'year': '2021', 'constituency': 'Bhawanipur', 'result': 'Won'},
          {'year': '2021', 'constituency': 'Nandigram', 'result': 'Lost'},
          {'year': '2011', 'constituency': 'Bhawanipur', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2011, 5, 20),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'ak_aap',
        name: 'Arvind Kejriwal',
        party: 'AAP',
        state: 'Delhi',
        constituency: 'New Delhi',
        photoUrl: 'https://images.unsplash.com/photo-1519345182560-3f2917c472ef?q=80&w=600&auto=format&fit=crop',
        education: 'B.Tech. Mechanical Engineering (IIT Kharagpur, 1989)',
        gender: 'Male',
        age: 56,
        criminalCases: 3,
        assets: 32300000,
        liabilities: 0,
        attendancePercentage: 0,
        questionsAsked: 0,
        debatesParticipated: 0,
        billsIntroduced: 0,
        twitterHandle: '@ArvindKejriwal',
        criminalCaseDetails: [
          {'description': 'Delhi Excise Policy scam — money laundering (PMLA)', 'court': 'Supreme Court / Rouse Avenue Court', 'status': 'On Bail', 'year': '2023'},
          {'description': 'Defamation case filed by Nitin Gadkari', 'court': 'Delhi Metropolitan Court', 'status': 'Pending', 'year': '2014'},
          {'description': 'Criminal conspiracy in excise case (CBI FIR)', 'court': 'CBI Special Court', 'status': 'Pending', 'year': '2023'},
        ],
        achievements: [
          'Delhi government school transformation — world-class infrastructure (2015–2020)',
          'Mohalla Clinic — 500+ primary health clinics across Delhi (2015)',
          'Free water (20,000 litres/month) and electricity (200 units) for Delhi residents',
          'Led India Against Corruption movement with Anna Hazare (2011)',
          'Ramon Magsaysay Award for Emergent Leadership (2006)',
          'AAP won Punjab state elections (2022)',
        ],
        publicPromises: [
          'Free quality education in Delhi | Fulfilled | Announced 2015',
          'Affordable healthcare — Mohalla Clinics | Fulfilled | Announced 2015',
          'Free water (20,000L/month) for every household | Fulfilled | Announced 2015',
          'End corruption — Jan Lokpal Bill | Unfulfilled | Announced 2012',
          'Clean Delhi — reduce pollution | Partially Fulfilled | Announced 2015',
          'Create 8 lakh jobs annually | Unfulfilled | Announced 2020',
        ],
        electionHistory: [
          {'year': '2020', 'constituency': 'New Delhi', 'result': 'Won'},
          {'year': '2015', 'constituency': 'New Delhi', 'result': 'Won'},
          {'year': '2013', 'constituency': 'New Delhi', 'result': 'Won'},
          {'year': '2012', 'constituency': 'Varanasi (LS)', 'result': 'Lost'},
        ],
        isActive: true,
        createdAt: DateTime(2012, 11, 26),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'ya_bjp',
        name: 'Yogi Adityanath',
        party: 'BJP',
        state: 'Uttar Pradesh',
        constituency: 'Gorakhpur',
        photoUrl: 'https://images.unsplash.com/photo-1556157382-97eda2d62296?q=80&w=600&auto=format&fit=crop',
        education: 'B.Sc. Mathematics (Hemwati Nandan Bahuguna Garhwal University)',
        gender: 'Male',
        age: 52,
        criminalCases: 4,
        assets: 16200000,
        liabilities: 0,
        attendancePercentage: 58.0,
        questionsAsked: 20,
        debatesParticipated: 10,
        billsIntroduced: 0,
        twitterHandle: '@myaboragiadityanath',
        criminalCaseDetails: [
          {'description': 'Attempt to murder (IPC 307)', 'court': 'Gorakhpur Court', 'status': 'Pending', 'year': '2007'},
          {'description': 'Rioting and criminal intimidation', 'court': 'Gorakhpur Court', 'status': 'Pending', 'year': '2007'},
          {'description': 'Defiling place of worship (IPC 295)', 'court': 'Gorakhpur Court', 'status': 'Pending', 'year': '2005'},
          {'description': 'Promoting enmity between groups', 'court': 'Allahabad HC', 'status': 'Pending', 'year': '2007'},
        ],
        questionDetails: [
          {'topic': 'Development of Gorakhpur district', 'date': 'Feb 2016', 'session': 'Budget Session'},
          {'topic': 'Fertilizer subsidy for UP farmers', 'date': 'Mar 2015', 'session': 'Budget Session'},
          {'topic': 'AIIMS establishment in Gorakhpur', 'date': 'Dec 2014', 'session': 'Winter Session'},
        ],
        debateDetails: [
          {'topic': 'Communal violence prevention bill', 'date': 'Aug 2014', 'summary': 'Opposed the bill citing constitutional concerns'},
          {'topic': 'Cow slaughter ban', 'date': 'Mar 2016', 'summary': 'Advocated for nationwide ban on cow slaughter'},
        ],
        achievements: [
          'UP crime control — encounter policy reduced major crimes (2017–present)',
          'Industrial corridor development — Defence Corridor in Bundelkhand',
          'Ram Mandir construction oversight and inauguration support (2024)',
          'Five-time consecutive Lok Sabha MP from Gorakhpur (1998–2017)',
          'Won two consecutive UP CM terms (2017, 2022)',
        ],
        publicPromises: [
          'Make UP a \$1 trillion economy | Pending | Announced 2022',
          'Zero tolerance for crime — encounter policy | Fulfilled | Announced 2017',
          'End mafia raj in UP | Partially Fulfilled | Announced 2017',
          'Free tablets/smartphones for students | Fulfilled | Announced 2022',
          'Complete expressway network across UP | Partially Fulfilled | Announced 2017',
        ],
        electionHistory: [
          {'year': '2022', 'constituency': 'Gorakhpur Urban (Assembly)', 'result': 'Won'},
          {'year': '2014', 'constituency': 'Gorakhpur (Lok Sabha)', 'result': 'Won'},
          {'year': '2009', 'constituency': 'Gorakhpur (Lok Sabha)', 'result': 'Won'},
          {'year': '2004', 'constituency': 'Gorakhpur (Lok Sabha)', 'result': 'Won'},
          {'year': '1998', 'constituency': 'Gorakhpur (Lok Sabha)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(1998, 3, 1),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'ns_bjp',
        name: 'Nirmala Sitharaman',
        party: 'BJP',
        state: 'Karnataka',
        constituency: 'Rajya Sabha',
        photoUrl: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?q=80&w=600&auto=format&fit=crop',
        education: 'M.A. Economics, M.Phil. (JNU)',
        gender: 'Female',
        age: 65,
        criminalCases: 0,
        assets: 27700000,
        liabilities: 0,
        attendancePercentage: 80.0,
        questionsAsked: 0,
        debatesParticipated: 25,
        billsIntroduced: 8,
        twitterHandle: '@nsaboraitharaman',
        achievements: [
          'India\'s first full-time female Finance Minister',
          'Corporate tax reduction to 22%',
          'Aatmanirbhar Bharat stimulus packages',
          'Faceless tax assessment system',
        ],
        publicPromises: [
          'Simplified tax regime',
          'Infrastructure investment boost',
        ],
        isActive: true,
        createdAt: DateTime(2019, 5, 31),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'sj_bjp',
        name: 'S. Jaishankar',
        party: 'BJP',
        state: 'Gujarat',
        constituency: 'Rajya Sabha',
        photoUrl: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?q=80&w=600&auto=format&fit=crop',
        education: 'Ph.D. International Relations (JNU)',
        gender: 'Male',
        age: 69,
        criminalCases: 0,
        assets: 89000000,
        liabilities: 0,
        attendancePercentage: 75.0,
        questionsAsked: 0,
        debatesParticipated: 30,
        billsIntroduced: 0,
        twitterHandle: '@DrSJaishankar',
        achievements: [
          'India-US Nuclear Deal negotiator',
          'Strengthened India-Japan ties',
          'Balanced approach to Russia-Ukraine conflict',
          'G20 Presidency diplomatic success',
        ],
        publicPromises: [
          'India as leading global voice',
          'Protect Indian diaspora worldwide',
        ],
        isActive: true,
        createdAt: DateTime(2019, 5, 31),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'mks_dmk',
        name: 'M.K. Stalin',
        party: 'DMK',
        state: 'Tamil Nadu',
        constituency: 'Kolathur',
        photoUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=600&auto=format&fit=crop',
        education: 'B.A. History',
        gender: 'Male',
        age: 71,
        criminalCases: 2,
        assets: 125000000,
        liabilities: 0,
        attendancePercentage: 0,
        questionsAsked: 0,
        debatesParticipated: 0,
        billsIntroduced: 0,
        twitterHandle: '@mkstalin',
        achievements: [
          'Tamil Nadu breakfast scheme for students',
          'Attracted major investments to Tamil Nadu',
          'Free bus travel for women',
        ],
        publicPromises: [
          'Dravidian model of governance',
          'Social justice and reservation protection',
        ],
        isActive: true,
        createdAt: DateTime(2021, 5, 7),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'ay_sp',
        name: 'Akhilesh Yadav',
        party: 'SP',
        state: 'Uttar Pradesh',
        constituency: 'Kannauj',
        photoUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=600&auto=format&fit=crop',
        education: 'M.Sc. Environmental Engineering (Australia)',
        gender: 'Male',
        age: 51,
        criminalCases: 0,
        assets: 370000000,
        liabilities: 0,
        attendancePercentage: 45.0,
        questionsAsked: 5,
        debatesParticipated: 12,
        billsIntroduced: 0,
        twitterHandle: '@aboraadavakhilesh',
        achievements: [
          'Agra-Lucknow Expressway construction',
          'Metro expansion in Lucknow',
          'Laptop distribution for students',
        ],
        publicPromises: [
          'Youth employment',
          'Anti-bulldozer politics',
        ],
        isActive: true,
        createdAt: DateTime(2012, 3, 15),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'np_bjd',
        name: 'Naveen Patnaik',
        party: 'BJD',
        state: 'Odisha',
        constituency: 'Hinjili',
        photoUrl: 'https://images.unsplash.com/photo-1480455624313-e29b44bbfde1?q=80&w=600&auto=format&fit=crop',
        education: 'B.A. (Doon School, Delhi University)',
        gender: 'Male',
        age: 78,
        criminalCases: 0,
        assets: 630000000,
        liabilities: 0,
        attendancePercentage: 0,
        questionsAsked: 0,
        debatesParticipated: 0,
        billsIntroduced: 0,
        twitterHandle: '@Aboraaeen_BJD',
        achievements: [
          'Five consecutive terms as CM',
          'Disaster management excellence (Cyclone Fani)',
          'KALIA scheme for farmers',
          'Mission Shakti women empowerment',
        ],
        publicPromises: [
          'Odisha as sports capital',
          'Transform Odisha into investment hub',
        ],
        isActive: true,
        createdAt: DateTime(2000, 3, 5),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'si_bjp',
        name: 'Smriti Irani',
        party: 'BJP',
        state: 'Uttar Pradesh',
        constituency: 'Amethi',
        photoUrl: 'https://images.unsplash.com/photo-1594744803329-e58b31de8bf5?q=80&w=600&auto=format&fit=crop',
        education: 'B.Com. (School of Open Learning, Delhi University)',
        gender: 'Female',
        age: 48,
        criminalCases: 0,
        assets: 93000000,
        liabilities: 3500000,
        attendancePercentage: 70.0,
        questionsAsked: 0,
        debatesParticipated: 20,
        billsIntroduced: 2,
        twitterHandle: '@smaboraitiiraborani',
        achievements: [
          'Defeated Rahul Gandhi in Amethi (2019)',
          'Beti Bachao Beti Padhao campaign',
          'One-stop centres for women safety',
        ],
        publicPromises: [
          'Women empowerment',
          'Amethi development',
        ],
        isActive: true,
        createdAt: DateTime(2014, 5, 26),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'rn_bjp',
        name: 'Rajnath Singh',
        party: 'BJP',
        state: 'Uttar Pradesh',
        constituency: 'Lucknow',
        photoUrl: 'https://images.unsplash.com/photo-1504257432389-52343af06ae3?q=80&w=600&auto=format&fit=crop',
        education: 'M.A. Political Science',
        gender: 'Male',
        age: 73,
        criminalCases: 0,
        assets: 47000000,
        liabilities: 2000000,
        attendancePercentage: 55.0,
        questionsAsked: 0,
        debatesParticipated: 15,
        billsIntroduced: 0,
        twitterHandle: '@rajaboraathsingh',
        achievements: [
          'Defence Minister overseeing Rafale induction',
          'Emergency landing on Agra-Lucknow Expressway (IAF exercise)',
          'Former BJP President',
        ],
        publicPromises: [
          'Strengthen India\'s defence capabilities',
          'Self-reliance in defence production',
        ],
        isActive: true,
        createdAt: DateTime(2014, 5, 26),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'pk_aap',
        name: 'Bhagwant Mann',
        party: 'AAP',
        state: 'Punjab',
        constituency: 'Dhuri',
        photoUrl: 'https://images.unsplash.com/photo-1531384441138-2736e62e0919?q=80&w=600&auto=format&fit=crop',
        education: 'B.A. (DAV College Chandigarh)',
        gender: 'Male',
        age: 50,
        criminalCases: 0,
        assets: 48000000,
        liabilities: 0,
        attendancePercentage: 0,
        questionsAsked: 0,
        debatesParticipated: 0,
        billsIntroduced: 0,
        twitterHandle: '@BhagwantMann',
        achievements: [
          'Punjab CM — anti-corruption drive',
          'Doorstep ration delivery scheme',
          'Schools of Eminence program',
        ],
        publicPromises: [
          'End corruption in Punjab',
          'Revive agriculture and industry',
        ],
        isActive: true,
        createdAt: DateTime(2022, 3, 16),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'my_bsp',
        name: 'Mayawati',
        party: 'BSP',
        state: 'Uttar Pradesh',
        constituency: 'N/A (Rajya Sabha)',
        photoUrl: 'https://images.unsplash.com/photo-1551836022-deb4988cc6c0?q=80&w=600&auto=format&fit=crop',
        education: 'B.A., B.Ed., LL.B.',
        gender: 'Female',
        age: 68,
        criminalCases: 0,
        assets: 1110000000,
        liabilities: 0,
        attendancePercentage: 0,
        questionsAsked: 0,
        debatesParticipated: 0,
        billsIntroduced: 0,
        twitterHandle: '@Mayawati',
        achievements: [
          'First Dalit woman Chief Minister of any state',
          'Four-time UP Chief Minister',
          'Ambedkar memorial construction',
        ],
        publicPromises: [
          'Dalit empowerment',
          'Social justice',
        ],
        isActive: true,
        createdAt: DateTime(1995, 6, 3),
        updatedAt: DateTime.now(),
      ),
      // ── NEW: Odisha BJP ──
      PoliticianModel(
        id: 'dp_bjp',
        name: 'Dharmendra Pradhan',
        party: 'BJP',
        state: 'Odisha',
        constituency: 'Rajya Sabha (Madhya Pradesh)',
        education: 'M.A. Political Science (Utkal University)',
        gender: 'Male',
        age: 55,
        criminalCases: 0,
        assets: 112000000,
        liabilities: 3000000,
        attendancePercentage: 72.0,
        questionsAsked: 12,
        debatesParticipated: 28,
        billsIntroduced: 0,
        twitterHandle: '@dpaboradhan',
        achievements: [
          'Union Education Minister — NEP 2020 implementation (2021–present)',
          'Union Petroleum Minister — Ujjwala Yojana (2014–2021)',
          '10 crore+ LPG connections under Ujjwala scheme',
          'BJP\'s key strategist for Odisha victory (2024)',
        ],
        publicPromises: [
          'NEP 2020 full implementation | Partially Fulfilled | Announced 2021',
          'Skill India expansion to 40 crore youth | Pending | Announced 2022',
          'Mother tongue medium education | Partially Fulfilled | Announced 2021',
        ],
        electionHistory: [
          {'year': '2024', 'constituency': 'Sambalpur', 'result': 'Won'},
          {'year': '2018', 'constituency': 'Rajya Sabha (MP)', 'result': 'Won'},
          {'year': '2012', 'constituency': 'Rajya Sabha (Bihar)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2012, 4, 1),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'mm_bjp',
        name: 'Mohan Charan Majhi',
        party: 'BJP',
        state: 'Odisha',
        constituency: 'Keonjhar',
        education: 'B.A. (Ramadevi Women\'s University)',
        gender: 'Male',
        age: 52,
        criminalCases: 0,
        assets: 18000000,
        attendancePercentage: 0,
        twitterHandle: '@MohanMOdisha',
        achievements: [
          'First tribal Chief Minister of Odisha (June 2024)',
          'Three-time MLA from Keonjhar',
          'Led BJP to historic victory ending 24-year BJD rule',
        ],
        publicPromises: [
          'Tribal welfare and forest rights | Pending | Announced 2024',
          'Industrial development in Keonjhar | Pending | Announced 2024',
          'Anti-corruption drive in Odisha | Pending | Announced 2024',
        ],
        electionHistory: [
          {'year': '2024', 'constituency': 'Keonjhar (Assembly)', 'result': 'Won'},
          {'year': '2019', 'constituency': 'Keonjhar (Assembly)', 'result': 'Won'},
          {'year': '2014', 'constituency': 'Keonjhar (Assembly)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2014, 5, 1),
        updatedAt: DateTime.now(),
      ),
      // ── NEW: Andhra Pradesh ──
      PoliticianModel(
        id: 'cbn_tdp',
        name: 'N. Chandrababu Naidu',
        party: 'TDP',
        state: 'Andhra Pradesh',
        constituency: 'Kuppam',
        education: 'M.A. Economics (Sri Venkateswara University)',
        gender: 'Male',
        age: 74,
        criminalCases: 1,
        assets: 8310000000,
        liabilities: 120000000,
        attendancePercentage: 0,
        twitterHandle: '@ncaborbn',
        criminalCaseDetails: [
          {'description': 'Skill Development Corporation scam (AP CID)', 'court': 'AP High Court', 'status': 'Acquitted', 'year': '2023'},
        ],
        achievements: [
          'Transformed Hyderabad into IT hub — HITEC City (1995–2004)',
          'Pioneered e-governance in India as AP CM',
          'Built Amaravati as new AP capital (2014–2019)',
          'NDA ally — returned to power as AP CM (2024)',
        ],
        publicPromises: [
          'Complete Amaravati capital city | Pending | Announced 2024',
          'Special Category Status for AP | Pending | Announced 2014',
          'Reverse YSRCP welfare schemes selectively | Partially Fulfilled | Announced 2024',
        ],
        electionHistory: [
          {'year': '2024', 'constituency': 'Kuppam (Assembly)', 'result': 'Won'},
          {'year': '2019', 'constituency': 'Kuppam (Assembly)', 'result': 'Won'},
          {'year': '2014', 'constituency': 'Kuppam (Assembly)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(1995, 9, 1),
        updatedAt: DateTime.now(),
      ),
      // ── NEW: Bihar ──
      PoliticianModel(
        id: 'nk_jdu',
        name: 'Nitish Kumar',
        party: 'JD(U)',
        state: 'Bihar',
        constituency: 'Bihar CM (MLC)',
        education: 'B.Tech. Electrical (NIT Patna)',
        gender: 'Male',
        age: 73,
        criminalCases: 0,
        assets: 15000000,
        attendancePercentage: 0,
        twitterHandle: '@NitishKumar',
        achievements: [
          'Nine-time Bihar Chief Minister',
          'Transformed Bihar\'s roads and education infrastructure',
          'Prohibition (liquor ban) in Bihar (2016)',
          'Seven Resolves (Saat Nischay) — governance program',
        ],
        publicPromises: [
          'Complete prohibition in Bihar | Fulfilled | Announced 2016',
          '50% reservation for women in local bodies | Fulfilled | Announced 2006',
          'Make Bihar a developed state | Partially Fulfilled | Announced 2005',
          'Caste census for Bihar | Fulfilled | Announced 2022',
        ],
        electionHistory: [
          {'year': '2020', 'constituency': 'Bihar (NDA alliance)', 'result': 'Won'},
          {'year': '2015', 'constituency': 'Bihar (Mahagathbandhan)', 'result': 'Won'},
          {'year': '2010', 'constituency': 'Bihar (JDU-BJP)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2000, 3, 3),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'ty_rjd',
        name: 'Tejashwi Yadav',
        party: 'RJD',
        state: 'Bihar',
        constituency: 'Raghopur',
        education: 'Class 12 (Delhi Public School)',
        gender: 'Male',
        age: 35,
        criminalCases: 1,
        assets: 56000000,
        attendancePercentage: 0,
        twitterHandle: '@aboratejaborashwi',
        criminalCaseDetails: [
          {'description': 'IRCTC land-for-jobs scam (ED/CBI)', 'court': 'Delhi HC', 'status': 'Pending', 'year': '2022'},
        ],
        achievements: [
          'Youngest Deputy CM of Bihar (age 26, 2015)',
          'Led RJD to largest party in 2020 Bihar elections',
          '10 lakh jobs promise galvanized youth vote',
        ],
        publicPromises: [
          '10 lakh government jobs immediately | Partially Fulfilled | Announced 2020',
          'End prohibition in Bihar | Pending | Announced 2023',
          'Caste-based census | Fulfilled | Announced 2022',
        ],
        electionHistory: [
          {'year': '2020', 'constituency': 'Raghopur (Assembly)', 'result': 'Won'},
          {'year': '2015', 'constituency': 'Raghopur (Assembly)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2015, 11, 1),
        updatedAt: DateTime.now(),
      ),
      // ── NEW: Karnataka ──
      PoliticianModel(
        id: 'sd_inc',
        name: 'Siddaramaiah',
        party: 'INC',
        state: 'Karnataka',
        constituency: 'Varuna',
        education: 'LL.B. (Mysore University)',
        gender: 'Male',
        age: 76,
        criminalCases: 0,
        assets: 51000000,
        attendancePercentage: 0,
        twitterHandle: '@sidaboradamaiah',
        achievements: [
          'Karnataka CM — won landslide 2023 victory for Congress',
          'Introduced Anna Bhagya — 10kg free rice scheme',
          'Gruha Lakshmi — ₹2,000/month for women household heads',
          'Shakti — free bus travel for women in Karnataka',
        ],
        publicPromises: [
          'Anna Bhagya — 10kg free rice to BPL families | Fulfilled | Announced 2023',
          'Gruha Lakshmi — ₹2,000/month to women | Fulfilled | Announced 2023',
          'Shakti — free bus travel for women | Fulfilled | Announced 2023',
          'Yuva Nidhi — ₹3,000/month for unemployed graduates | Fulfilled | Announced 2023',
        ],
        electionHistory: [
          {'year': '2023', 'constituency': 'Varuna (Assembly)', 'result': 'Won'},
          {'year': '2018', 'constituency': 'Chamundeshwari (Assembly)', 'result': 'Lost'},
          {'year': '2013', 'constituency': 'Varuna (Assembly)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2013, 5, 13),
        updatedAt: DateTime.now(),
      ),
      // ── NEW: Telangana ──
      PoliticianModel(
        id: 'rr_inc',
        name: 'Revanth Reddy',
        party: 'INC',
        state: 'Telangana',
        constituency: 'Kodangal',
        education: 'B.Com. (Osmania University)',
        gender: 'Male',
        age: 54,
        criminalCases: 2,
        assets: 350000000,
        attendancePercentage: 0,
        twitterHandle: '@reaboraanthreddy',
        achievements: [
          'Telangana CM after historic Congress victory (Dec 2023)',
          'Defeated 10-year BRS/TRS rule',
          'Farm loan waiver of ₹2 lakh per farmer',
        ],
        publicPromises: [
          'Farm loan waiver up to ₹2 lakh | Partially Fulfilled | Announced 2023',
          '200 units free electricity | Fulfilled | Announced 2023',
          'Indiramma housing scheme — 5 lakh houses | Pending | Announced 2023',
        ],
        electionHistory: [
          {'year': '2023', 'constituency': 'Kodangal (Assembly)', 'result': 'Won'},
          {'year': '2019', 'constituency': 'Malkajgiri (Lok Sabha)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2023, 12, 7),
        updatedAt: DateTime.now(),
      ),
      PoliticianModel(
        id: 'kcr_brs',
        name: 'K. Chandrashekhar Rao',
        party: 'BRS',
        state: 'Telangana',
        constituency: 'Gajwel',
        education: 'B.A., LL.B. (Osmania University)',
        gender: 'Male',
        age: 70,
        criminalCases: 0,
        assets: 230000000,
        attendancePercentage: 0,
        twitterHandle: '@KCRaboraOffice',
        achievements: [
          'Architect of Telangana state — led statehood movement (2001–2014)',
          'First Chief Minister of Telangana (2014)',
          'Kaleshwaram irrigation project — world\'s largest lift irrigation',
          'Rythu Bandhu — direct cash to farmers (₹10,000/acre/year)',
        ],
        publicPromises: [
          'Rythu Bandhu cash transfer to farmers | Fulfilled | Announced 2018',
          'Dalit Bandhu — ₹10 lakh per Dalit family | Partially Fulfilled | Announced 2021',
          'Make Telangana number 1 state in India | Partially Fulfilled | Announced 2014',
        ],
        electionHistory: [
          {'year': '2023', 'constituency': 'Gajwel (Assembly)', 'result': 'Lost'},
          {'year': '2018', 'constituency': 'Gajwel (Assembly)', 'result': 'Won'},
          {'year': '2014', 'constituency': 'Gajwel (Assembly)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2001, 4, 27),
        updatedAt: DateTime.now(),
      ),
      // ── NEW: AP YSRCP ──
      PoliticianModel(
        id: 'jmr_ysrcp',
        name: 'Y.S. Jagan Mohan Reddy',
        party: 'YSR Congress',
        state: 'Andhra Pradesh',
        constituency: 'Pulivendula',
        education: 'B.Com., MBA (incomplete)',
        gender: 'Male',
        age: 51,
        criminalCases: 11,
        assets: 5100000000,
        liabilities: 160000000,
        attendancePercentage: 0,
        twitterHandle: '@yaboraaborajagan',
        criminalCaseDetails: [
          {'description': 'Disproportionate assets case (CBI)', 'court': 'CBI Special Court', 'status': 'Pending', 'year': '2012'},
          {'description': 'Quid pro quo investments case (ED/CBI)', 'court': 'CBI Special Court', 'status': 'Pending', 'year': '2013'},
        ],
        achievements: [
          'AP CM (2019–2024) with record 151/175 seats',
          'Amma Vodi — ₹15,000/year for mothers of school children',
          'YSR Rythu Bharosa — farmer income support',
          'Jagananna Vasathi Deevena — hostel fee reimbursement',
          '3,500 km walk — Praja Sankalpa Yatra (2017)',
        ],
        publicPromises: [
          'Navaratnalu (9 welfare schemes) | Fulfilled | Announced 2019',
          'English medium in all govt schools | Fulfilled | Announced 2019',
          'Amma Vodi — ₹15,000 for school mothers | Fulfilled | Announced 2019',
          'Reverse privatisation of Visakhapatnam steel | Unfulfilled | Announced 2020',
        ],
        electionHistory: [
          {'year': '2024', 'constituency': 'Pulivendula (Assembly)', 'result': 'Won'},
          {'year': '2019', 'constituency': 'Pulivendula (Assembly)', 'result': 'Won'},
          {'year': '2014', 'constituency': 'Pulivendula (Assembly)', 'result': 'Won'},
          {'year': '2011', 'constituency': 'Kadapa (Lok Sabha By-poll)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(2011, 3, 12),
        updatedAt: DateTime.now(),
      ),
      // ── NEW: Rajasthan ──
      PoliticianModel(
        id: 'ag_inc',
        name: 'Ashok Gehlot',
        party: 'INC',
        state: 'Rajasthan',
        constituency: 'Sardarpura',
        education: 'B.Com., LL.B., M.A. Economics',
        gender: 'Male',
        age: 73,
        criminalCases: 0,
        assets: 190000000,
        attendancePercentage: 0,
        twitterHandle: '@ashokgehlot51',
        achievements: [
          'Three-time Rajasthan Chief Minister (1998, 2008, 2018)',
          'Chiranjeevi health insurance — ₹25 lakh free treatment',
          'Indira Rasoi — ₹8 meal scheme across Rajasthan',
          'Right to health bill — first in India',
        ],
        publicPromises: [
          'Chiranjeevi — free ₹25 lakh health insurance | Fulfilled | Announced 2021',
          'Indira Rasoi — ₹8 meals for poor | Fulfilled | Announced 2020',
          'Old pension scheme restoration | Fulfilled | Announced 2022',
          '1 lakh government jobs | Partially Fulfilled | Announced 2019',
        ],
        electionHistory: [
          {'year': '2023', 'constituency': 'Sardarpura (Assembly)', 'result': 'Lost'},
          {'year': '2018', 'constituency': 'Sardarpura (Assembly)', 'result': 'Won'},
          {'year': '2008', 'constituency': 'Sardarpura (Assembly)', 'result': 'Won'},
        ],
        isActive: true,
        createdAt: DateTime(1998, 12, 1),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
