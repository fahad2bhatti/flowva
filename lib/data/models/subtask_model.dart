import 'package:cloud_firestore/cloud_firestore.dart';

/// SubtaskModel — single source of truth for subtask data schema.
///
/// Subtasks live at groups/{groupId}/tasks/{taskId}/subtasks and are
/// read / written by TaskRepository (getSubtasks, addSubtask,
/// toggleSubtask, deleteSubtask). They are displayed ordered by
/// 'order' first, then 'createdAt'.

class SubtaskModel {
  final String id;
  final String title;
  final bool isCompleted;
  final Timestamp createdAt;
  final int order;

  const SubtaskModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
    this.order = 0,
  });

  // ── Deserialize ─────────────────────────────────────────────────────────
  factory SubtaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return SubtaskModel.fromMap(data, doc.id);
  }

  factory SubtaskModel.fromMap(Map<String, dynamic> map, String id) {
    return SubtaskModel(
      id: id,
      title: map['title'] as String? ?? '',
      isCompleted: map['isCompleted'] as bool? ?? false,
      createdAt: map['createdAt'] as Timestamp? ?? Timestamp.now(),
      order: (map['order'] as num?)?.toInt() ?? 0,
    );
  }

  // ── Serialize ────────────────────────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isCompleted': isCompleted,
      'createdAt': createdAt,
      'order': order,
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  // ── copyWith ─────────────────────────────────────────────────────────────
  SubtaskModel copyWith({String? title, bool? isCompleted, int? order}) {
    return SubtaskModel(
      id: id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      order: order ?? this.order,
    );
  }
}
