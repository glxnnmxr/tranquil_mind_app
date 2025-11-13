import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/shared_content.dart';

class SharedContentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<SharedContent>> getSharedContent() {
    return _firestore
        .collection('shared_content')
        .orderBy('dateCreated', descending: true)
        .snapshots()
        .map((snapshot) {
          final contentList =
              snapshot.docs
                  .map((doc) => SharedContent.fromMap(doc.data(), doc.id))
                  .toList();

          return contentList;
        });
  }

  Future<void> addSharedContent({
    required String title,
    required String content,
    required String category,
    String? imageUrl,
    String? authorName,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final finalAuthorName =
        authorName?.trim().isNotEmpty == true
            ? authorName!.trim()
            : "Anonymous User";

    final data = {
      'title': title,
      'content': content,
      'authorId': user.uid,
      'authorName': finalAuthorName,
      'dateCreated': DateTime.now().toIso8601String(),
      'imageUrl': imageUrl,
      'category': category,
    };

    await _firestore.collection('shared_content').add(data);
  }

  Future<void> deleteSharedContent(String contentId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    if (contentId.isEmpty) {
      throw Exception('Content ID cannot be empty');
    }

    try {
      final doc =
          await _firestore.collection('shared_content').doc(contentId).get();

      if (!doc.exists) {
        throw Exception('Content not found');
      }

      final content = SharedContent.fromMap(doc.data() ?? {}, doc.id);

      if (content.authorId != user.uid) {
        throw Exception('You can only delete your own content');
      }

      await _firestore.collection('shared_content').doc(contentId).delete();
    } catch (_) {
      rethrow;
    }
  }

  Stream<List<SharedContent>> getSharedContentByCategory(String category) {
    return _firestore.collection('shared_content').snapshots().map((snapshot) {
      final allContent =
          snapshot.docs
              .map((doc) => SharedContent.fromMap(doc.data(), doc.id))
              .toList();

      final filteredContent =
          allContent.where((content) => content.category == category).toList()
            ..sort((a, b) => b.dateCreated.compareTo(a.dateCreated));

      return filteredContent;
    });
  }
}
