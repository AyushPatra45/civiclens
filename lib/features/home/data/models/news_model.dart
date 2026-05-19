import 'package:cloud_firestore/cloud_firestore.dart';

/// News article model for CivicLens
class NewsModel {
  final String id;
  final String title;
  final String description;
  final String content;
  final String? imageUrl;
  final String source;
  final String? sourceUrl;
  final String author;
  final String category;
  final List<String> tags;
  final DateTime publishedAt;
  final DateTime createdAt;

  // Verification fields
  final bool isVerified;
  final bool isFake;
  final double? trustScore;
  final String? factCheckSummary;
  final String? aiSummary;

  // Engagement
  final int views;
  final int shares;
  final int bookmarks;

  // Related
  final List<String> relatedNewsIds;
  final List<String> mentionedPoliticians;

  const NewsModel({
    required this.id,
    required this.title,
    required this.description,
    this.content = '',
    this.imageUrl,
    required this.source,
    this.sourceUrl,
    this.author = 'Unknown',
    this.category = 'Politics',
    this.tags = const [],
    required this.publishedAt,
    required this.createdAt,
    this.isVerified = false,
    this.isFake = false,
    this.trustScore,
    this.factCheckSummary,
    this.aiSummary,
    this.views = 0,
    this.shares = 0,
    this.bookmarks = 0,
    this.relatedNewsIds = const [],
    this.mentionedPoliticians = const [],
  });

  /// Create from Firestore document
  factory NewsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NewsModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      content: data['content'] ?? '',
      imageUrl: data['imageUrl'],
      source: data['source'] ?? 'Unknown',
      sourceUrl: data['sourceUrl'],
      author: data['author'] ?? 'Unknown',
      category: data['category'] ?? 'Politics',
      tags: List<String>.from(data['tags'] ?? []),
      publishedAt: (data['publishedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isVerified: data['isVerified'] ?? false,
      isFake: data['isFake'] ?? false,
      trustScore: (data['trustScore'] as num?)?.toDouble(),
      factCheckSummary: data['factCheckSummary'],
      aiSummary: data['aiSummary'],
      views: data['views'] ?? 0,
      shares: data['shares'] ?? 0,
      bookmarks: data['bookmarks'] ?? 0,
      relatedNewsIds: List<String>.from(data['relatedNewsIds'] ?? []),
      mentionedPoliticians: List<String>.from(data['mentionedPoliticians'] ?? []),
    );
  }

  /// Create from NewsAPI JSON
  factory NewsModel.fromNewsApi(Map<String, dynamic> json, {String? hintCategory}) {
    final title = (json['title'] ?? '').toString();
    final desc = (json['description'] ?? '').toString();
    String rawContent = (json['content'] ?? '').toString();
    
    // Clean truncated content from NewsAPI (removes "[+1234 chars]" suffix)
    rawContent = rawContent.replaceAll(RegExp(r'\s*\[\+\d+ chars\]$'), '');
    // If content is mostly truncated, use description instead
    if (rawContent.length < desc.length) {
      rawContent = desc;
    }

    return NewsModel(
      id: json['url']?.hashCode.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: desc,
      content: rawContent,
      imageUrl: json['urlToImage'],
      source: json['source']?['name'] ?? 'Unknown',
      sourceUrl: json['url'],
      author: json['author'] ?? 'Unknown',
      category: hintCategory ?? _detectCategory(title, desc),
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  /// Detect category from article text
  static String _detectCategory(String title, String description) {
    final text = '$title $description'.toLowerCase();
    if (RegExp(r'educat|school|university|student|teacher|exam|nep|cbse|iit|neet|college').hasMatch(text)) return 'Education';
    if (RegExp(r'defense|defence|military|army|navy|air force|isro|missile|soldier').hasMatch(text)) return 'Defense';
    if (RegExp(r'health|hospital|doctor|vaccine|aiims|medical|disease|pharma').hasMatch(text)) return 'Healthcare';
    if (RegExp(r'environment|climate|pollution|green|solar|renewable|emission|forest').hasMatch(text)) return 'Environment';
    if (RegExp(r'tech|startup|digital|software|ai |artificial|cyber|5g|app\b').hasMatch(text)) return 'Technology';
    if (RegExp(r'econom|gdp|budget|finance|rbi|market|tax|fiscal|inflation|rupee').hasMatch(text)) return 'Economy';
    if (RegExp(r'foreign|diplomat|bilateral|summit|g20|united nations|ambassador').hasMatch(text)) return 'Foreign Affairs';
    if (RegExp(r'social|welfare|poverty|caste|reservation|women|tribal|rural').hasMatch(text)) return 'Social Issues';
    return 'Politics';
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'content': content,
      'imageUrl': imageUrl,
      'source': source,
      'sourceUrl': sourceUrl,
      'author': author,
      'category': category,
      'tags': tags,
      'publishedAt': Timestamp.fromDate(publishedAt),
      'createdAt': Timestamp.fromDate(createdAt),
      'isVerified': isVerified,
      'isFake': isFake,
      'trustScore': trustScore,
      'factCheckSummary': factCheckSummary,
      'aiSummary': aiSummary,
      'views': views,
      'shares': shares,
      'bookmarks': bookmarks,
      'relatedNewsIds': relatedNewsIds,
      'mentionedPoliticians': mentionedPoliticians,
    };
  }

  /// Get verification status label
  String get verificationLabel {
    if (isFake) return 'Fake News';
    if (isVerified) return 'Verified';
    return 'Unverified';
  }

  NewsModel copyWith({
    String? id,
    String? title,
    String? description,
    String? content,
    String? imageUrl,
    String? source,
    String? sourceUrl,
    String? author,
    String? category,
    List<String>? tags,
    bool? isVerified,
    bool? isFake,
    double? trustScore,
    String? factCheckSummary,
    String? aiSummary,
    int? views,
    int? shares,
    int? bookmarks,
  }) {
    return NewsModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      source: source ?? this.source,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      author: author ?? this.author,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      publishedAt: publishedAt,
      createdAt: createdAt,
      isVerified: isVerified ?? this.isVerified,
      isFake: isFake ?? this.isFake,
      trustScore: trustScore ?? this.trustScore,
      factCheckSummary: factCheckSummary ?? this.factCheckSummary,
      aiSummary: aiSummary ?? this.aiSummary,
      views: views ?? this.views,
      shares: shares ?? this.shares,
      bookmarks: bookmarks ?? this.bookmarks,
      relatedNewsIds: relatedNewsIds,
      mentionedPoliticians: mentionedPoliticians,
    );
  }
}
