import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/subtask_model.dart';
import '../models/task_model.dart';

class TaskRepository {
  static final TaskRepository instance = TaskRepository._internal();
  TaskRepository._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  // ─────────────────────────────────────────────
  // Create Task
  // ─────────────────────────────────────────────

  Future<bool> createTask(String groupId, TaskModel task) async {
    try {
      await _firestore
          .collection('groups')
          .doc(groupId)
          .collection('tasks')
          .add(task.toMap());
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────────
  // Get Tasks Stream
  // ─────────────────────────────────────────────

  Stream<List<TaskModel>> getTasks(String groupId) {
    return _firestore
        .collection('groups')
        .doc(groupId)
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // ─────────────────────────────────────────────
  // Get My Tasks
  // ─────────────────────────────────────────────

  Stream<List<TaskModel>> getMyTasks() {
    return _firestore
        .collectionGroup('tasks')
        .where('assigneeId', isEqualTo: _uid)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  // ─────────────────────────────────────────────
  // Update Task Status
  // ─────────────────────────────────────────────

  Future<bool> updateTaskStatus(
    String groupId,
    String taskId,
    String status,
  ) async {
    try {
      await _firestore
          .collection('groups')
          .doc(groupId)
          .collection('tasks')
          .doc(taskId)
          .update({
            'status': status,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────────
  // Assign Task
  // ─────────────────────────────────────────────

  Future<bool> assignTask(
    String groupId,
    String taskId,
    String assigneeId,
  ) async {
    try {
      await _firestore
          .collection('groups')
          .doc(groupId)
          .collection('tasks')
          .doc(taskId)
          .update({
            'assigneeId': assigneeId,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────────
  // Subtasks — groups/{groupId}/tasks/{taskId}/subtasks
  // ─────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _subtasksRef(
    String groupId,
    String taskId,
  ) => _firestore
      .collection('groups')
      .doc(groupId)
      .collection('tasks')
      .doc(taskId)
      .collection('subtasks');

  Stream<List<SubtaskModel>> getSubtasks(String groupId, String taskId) {
    return _subtasksRef(groupId, taskId)
        .orderBy('order')
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => SubtaskModel.fromFirestore(doc)).toList(),
        );
  }

  Future<bool> addSubtask(String groupId, String taskId, String title) async {
    try {
      // New subtasks go at the end of the list.
      final existing = await _subtasksRef(groupId, taskId).get();
      await _subtasksRef(groupId, taskId).add({
        'title': title,
        'isCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
        'order': existing.docs.length,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleSubtask(
    String groupId,
    String taskId,
    String subtaskId,
    bool isCompleted,
  ) async {
    try {
      await _subtasksRef(
        groupId,
        taskId,
      ).doc(subtaskId).update({'isCompleted': isCompleted});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteSubtask(
    String groupId,
    String taskId,
    String subtaskId,
  ) async {
    try {
      await _subtasksRef(groupId, taskId).doc(subtaskId).delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────────
  // Delete Task
  // ─────────────────────────────────────────────

  Future<bool> deleteTask(String groupId, String taskId) async {
    try {
      await _firestore
          .collection('groups')
          .doc(groupId)
          .collection('tasks')
          .doc(taskId)
          .delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}
