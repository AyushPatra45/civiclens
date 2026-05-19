import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final List<String> bookmarkedNews;
  final List<String> savedPoliticians;
  final bool isAdmin;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.bookmarkedNews = const [],
    this.savedPoliticians = const [],
    this.isAdmin = false,
    required this.createdAt,
    required this.lastLoginAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      photoUrl: json['photoUrl'] as String?,
      bookmarkedNews: (json['bookmarkedNews'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      savedPoliticians: (json['savedPoliticians'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      isAdmin: json['isAdmin'] as bool? ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : DateTime.now(),
      lastLoginAt: json['lastLoginAt'] != null ? DateTime.parse(json['lastLoginAt'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'bookmarkedNews': bookmarkedNews,
      'savedPoliticians': savedPoliticians,
      'isAdmin': isAdmin,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    List<String>? bookmarkedNews,
    List<String>? savedPoliticians,
    bool? isAdmin,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      bookmarkedNews: bookmarkedNews ?? this.bookmarkedNews,
      savedPoliticians: savedPoliticians ?? this.savedPoliticians,
      isAdmin: isAdmin ?? this.isAdmin,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        photoUrl,
        bookmarkedNews,
        savedPoliticians,
        isAdmin,
        createdAt,
        lastLoginAt,
      ];
}
