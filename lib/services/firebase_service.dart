import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants/app_constants.dart';
import '../features/auth/data/models/user_model.dart';
import '../../firebase_options.dart';

/// Firebase service wrapper for common Firestore operations
class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─── Auth Helpers ──────────────────────────────────────────
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Check if the Firebase app is using a dummy API key
  bool get isDummyApiKey {
    try {
      final apiKey = DefaultFirebaseOptions.currentPlatform.apiKey;
      return apiKey == 'dummy_api_key_for_testing' || apiKey.isEmpty;
    } catch (e) {
      return true; // Fallback to dummy if options not configured
    }
  }

  // ─── Users ─────────────────────────────────────────────────

  /// Create or update user document in Firestore
  Future<void> saveUserData(UserModel user) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(user.toJson(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to save user data: $e');
    }
  }

  /// Get user data by UID
  Future<UserModel?> getUserData(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();
    if (doc.exists) {
      return UserModel.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  /// Stream user data
  Stream<UserModel?> streamUserData(String uid) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromJson(doc.data() as Map<String, dynamic>) : null);
  }

  // ─── Generic CRUD ──────────────────────────────────────────

  /// Add a document to a collection
  Future<DocumentReference> addDocument(
    String collection,
    Map<String, dynamic> data,
  ) async {
    try {
      return await _firestore.collection(collection).add(data);
    } on FirebaseException catch (e) {
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to add data: $e');
    }
  }

  /// Update a document
  Future<void> updateDocument(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection(collection).doc(docId).update(data);
    } on FirebaseException catch (e) {
      throw Exception('Database update error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update data: $e');
    }
  }

  /// Delete a document
  Future<void> deleteDocument(String collection, String docId) async {
    try {
      await _firestore.collection(collection).doc(docId).delete();
    } on FirebaseException catch (e) {
      throw Exception('Database delete error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to delete data: $e');
    }
  }

  /// Get a single document
  Future<DocumentSnapshot> getDocument(String collection, String docId) async {
    try {
      return await _firestore.collection(collection).doc(docId).get();
    } on FirebaseException catch (e) {
      throw Exception('Database read error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to read data: $e');
    }
  }

  /// Get documents with query
  Future<QuerySnapshot> getDocuments(
    String collection, {
    List<List<dynamic>>? whereConditions,
    String? orderBy,
    bool descending = false,
    int? limit,
    DocumentSnapshot? startAfter,
  }) async {
    Query query = _firestore.collection(collection);

    if (whereConditions != null) {
      for (final condition in whereConditions) {
        query = query.where(condition[0], isEqualTo: condition.length > 2 ? condition[2] : condition[1]);
      }
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    try {
      return await query.get();
    } on FirebaseException catch (e) {
      throw Exception('Database query error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to execute query: $e');
    }
  }

  /// Stream documents from a collection
  Stream<QuerySnapshot> streamDocuments(
    String collection, {
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    Query query = _firestore.collection(collection);

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots();
  }

  // ─── Bookmarks ─────────────────────────────────────────────

  /// Toggle bookmark for a news article
  Future<bool> toggleBookmark(String userId, String newsId) async {
    final userRef = _firestore.collection(AppConstants.usersCollection).doc(userId);
    final userDoc = await userRef.get();
    final bookmarks = List<String>.from(userDoc.data()?['bookmarkedNews'] ?? []);

    if (bookmarks.contains(newsId)) {
      bookmarks.remove(newsId);
      await userRef.update({'bookmarkedNews': bookmarks});
      return false; // Removed
    } else {
      bookmarks.add(newsId);
      await userRef.update({'bookmarkedNews': bookmarks});
      return true; // Added
    }
  }

  /// Toggle saved politician
  Future<bool> toggleSavePolitician(String userId, String politicianId) async {
    final userRef = _firestore.collection(AppConstants.usersCollection).doc(userId);
    final userDoc = await userRef.get();
    final saved = List<String>.from(userDoc.data()?['savedPoliticians'] ?? []);

    if (saved.contains(politicianId)) {
      saved.remove(politicianId);
      await userRef.update({'savedPoliticians': saved});
      return false;
    } else {
      saved.add(politicianId);
      await userRef.update({'savedPoliticians': saved});
      return true;
    }
  }
}
