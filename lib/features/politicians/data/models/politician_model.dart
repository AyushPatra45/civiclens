import 'package:cloud_firestore/cloud_firestore.dart';

/// Politician profile model for CivicLens
class PoliticianModel {
  final String id;
  final String name;
  final String party;
  final String state;
  final String constituency;
  final String? photoUrl;
  final String? education;
  final String? gender;
  final int? age;

  // Legal / Financial
  final int criminalCases;
  final double assets;
  final double liabilities;

  // Parliamentary Performance
  final double attendancePercentage;
  final int questionsAsked;
  final int debatesParticipated;
  final int billsIntroduced;

  // Detailed records for interactive drill-down
  final List<Map<String, dynamic>> questionDetails;
  final List<Map<String, dynamic>> debateDetails;
  final List<Map<String, dynamic>> criminalCaseDetails;
  final List<Map<String, dynamic>> attendanceDetails;

  // Election History
  final List<Map<String, dynamic>> electionHistory;

  // Promises & Achievements
  final List<String> publicPromises;
  final List<String> achievements;

  // Social Media
  final String? twitterHandle;
  final String? facebookUrl;
  final String? instagramHandle;
  final String? websiteUrl;

  // Metadata
  final List<String> newsMentionIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  const PoliticianModel({
    required this.id,
    required this.name,
    required this.party,
    required this.state,
    required this.constituency,
    this.photoUrl,
    this.education,
    this.gender,
    this.age,
    this.criminalCases = 0,
    this.assets = 0,
    this.liabilities = 0,
    this.attendancePercentage = 0,
    this.questionsAsked = 0,
    this.debatesParticipated = 0,
    this.billsIntroduced = 0,
    this.questionDetails = const [],
    this.debateDetails = const [],
    this.criminalCaseDetails = const [],
    this.attendanceDetails = const [],
    this.electionHistory = const [],
    this.publicPromises = const [],
    this.achievements = const [],
    this.twitterHandle,
    this.facebookUrl,
    this.instagramHandle,
    this.websiteUrl,
    this.newsMentionIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
  });

  /// Create from Firestore document
  factory PoliticianModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PoliticianModel(
      id: doc.id,
      name: data['name'] ?? '',
      party: data['party'] ?? '',
      state: data['state'] ?? '',
      constituency: data['constituency'] ?? '',
      photoUrl: data['photoUrl'],
      education: data['education'],
      gender: data['gender'],
      age: data['age'],
      criminalCases: data['criminalCases'] ?? 0,
      assets: (data['assets'] as num?)?.toDouble() ?? 0,
      liabilities: (data['liabilities'] as num?)?.toDouble() ?? 0,
      attendancePercentage: (data['attendancePercentage'] as num?)?.toDouble() ?? 0,
      questionsAsked: data['questionsAsked'] ?? 0,
      debatesParticipated: data['debatesParticipated'] ?? 0,
      billsIntroduced: data['billsIntroduced'] ?? 0,
      questionDetails: List<Map<String, dynamic>>.from(data['questionDetails'] ?? []),
      debateDetails: List<Map<String, dynamic>>.from(data['debateDetails'] ?? []),
      criminalCaseDetails: List<Map<String, dynamic>>.from(data['criminalCaseDetails'] ?? []),
      attendanceDetails: List<Map<String, dynamic>>.from(data['attendanceDetails'] ?? []),
      electionHistory: List<Map<String, dynamic>>.from(data['electionHistory'] ?? []),
      publicPromises: List<String>.from(data['publicPromises'] ?? []),
      achievements: List<String>.from(data['achievements'] ?? []),
      twitterHandle: data['twitterHandle'],
      facebookUrl: data['facebookUrl'],
      instagramHandle: data['instagramHandle'],
      websiteUrl: data['websiteUrl'],
      newsMentionIds: List<String>.from(data['newsMentionIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'party': party,
      'state': state,
      'constituency': constituency,
      'photoUrl': photoUrl,
      'education': education,
      'gender': gender,
      'age': age,
      'criminalCases': criminalCases,
      'assets': assets,
      'liabilities': liabilities,
      'attendancePercentage': attendancePercentage,
      'questionsAsked': questionsAsked,
      'debatesParticipated': debatesParticipated,
      'billsIntroduced': billsIntroduced,
      'questionDetails': questionDetails,
      'debateDetails': debateDetails,
      'criminalCaseDetails': criminalCaseDetails,
      'attendanceDetails': attendanceDetails,
      'electionHistory': electionHistory,
      'publicPromises': publicPromises,
      'achievements': achievements,
      'twitterHandle': twitterHandle,
      'facebookUrl': facebookUrl,
      'instagramHandle': instagramHandle,
      'websiteUrl': websiteUrl,
      'newsMentionIds': newsMentionIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  /// Get net worth
  double get netWorth => assets - liabilities;

  /// Check if politician has criminal cases
  bool get hasCriminalCases => criminalCases > 0;

  PoliticianModel copyWith({
    String? name,
    String? party,
    String? state,
    String? constituency,
    String? photoUrl,
    String? education,
    int? criminalCases,
    double? assets,
    double? liabilities,
    double? attendancePercentage,
    int? questionsAsked,
    int? debatesParticipated,
    int? billsIntroduced,
    List<Map<String, dynamic>>? questionDetails,
    List<Map<String, dynamic>>? debateDetails,
    List<Map<String, dynamic>>? criminalCaseDetails,
    List<Map<String, dynamic>>? attendanceDetails,
    List<Map<String, dynamic>>? electionHistory,
    List<String>? publicPromises,
    List<String>? achievements,
    String? twitterHandle,
    String? facebookUrl,
    String? instagramHandle,
    String? websiteUrl,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return PoliticianModel(
      id: id,
      name: name ?? this.name,
      party: party ?? this.party,
      state: state ?? this.state,
      constituency: constituency ?? this.constituency,
      photoUrl: photoUrl ?? this.photoUrl,
      education: education ?? this.education,
      gender: gender,
      age: age,
      criminalCases: criminalCases ?? this.criminalCases,
      assets: assets ?? this.assets,
      liabilities: liabilities ?? this.liabilities,
      attendancePercentage: attendancePercentage ?? this.attendancePercentage,
      questionsAsked: questionsAsked ?? this.questionsAsked,
      debatesParticipated: debatesParticipated ?? this.debatesParticipated,
      billsIntroduced: billsIntroduced ?? this.billsIntroduced,
      questionDetails: questionDetails ?? this.questionDetails,
      debateDetails: debateDetails ?? this.debateDetails,
      criminalCaseDetails: criminalCaseDetails ?? this.criminalCaseDetails,
      attendanceDetails: attendanceDetails ?? this.attendanceDetails,
      electionHistory: electionHistory ?? this.electionHistory,
      publicPromises: publicPromises ?? this.publicPromises,
      achievements: achievements ?? this.achievements,
      twitterHandle: twitterHandle ?? this.twitterHandle,
      facebookUrl: facebookUrl ?? this.facebookUrl,
      instagramHandle: instagramHandle ?? this.instagramHandle,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      newsMentionIds: newsMentionIds,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
