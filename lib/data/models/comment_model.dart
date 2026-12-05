import 'package:cloud_firestore/cloud_firestore.dart';

/// CommentModel — single source of truth for comment data schema.
///
/// Comments live at groups/{groupId}/posts/{postId}/comments and are
/// written by PostRepository.addComment with the fields:
/// authorId, authorName, content, createdAt.
/// 'authorPhoto' is optional (older comments do not have it) and
/// defaults to ''.

class CommentModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorPhoto;
  final String content;
  final Timestamp createdAt;

  const CommentModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorPhoto = '',
    required this.content,
    required this.createdAt,
  });

  // ── Deserialize ─────────────────────────────────────────────────────────
  factory CommentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return CommentModel.fromMap(data, doc.id);
  }

  factory CommentModel.fromMap(Map<String, dynamic> map, String id) {
    return CommentModel(
      id: id,
      authorId: map['authorId'] as String? ?? '',
      authorName: map['authorName'] as String? ?? 'Unknown',
      authorPhoto: map['authorPhoto'] as String? ?? '',
      content: map['content'] as String? ?? '',
      createdAt: map['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  // ── Serialize ────────────────────────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorPhoto': authorPhoto,
      'content': content,
      'createdAt': createdAt,
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  // ── copyWith ─────────────────────────────────────────────────────────────
  CommentModel copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorPhoto,
    String? content,
    Timestamp? createdAt,
  }) {
    return CommentModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorPhoto: authorPhoto ?? this.authorPhoto,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
