import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/repositories/group_repository.dart';

/// MembersController — single entry point for group-member operations.
///
/// Thin wrapper over [GroupRepository] (the repository stays the
/// source of truth for member reads/writes) plus the two role helpers
/// the UI needs that don't belong to a single member document write:
/// [getMyRole] and [canManage]. Singleton, same pattern as
/// [ProfileController] / TaskController.
class MembersController {
  static final MembersController _instance = MembersController._internal();
  static MembersController get instance => _instance;
  MembersController._internal();

  final GroupRepository _groupRepo = GroupRepository.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // ─────────────────────────────────────────────
  // Members List
  // ─────────────────────────────────────────────

  /// Stream of a group's members. Each map is
  /// `{'user': UserModel, 'role': String}` — see
  /// [GroupRepository.getGroupMembers].
  Stream<List<Map<String, dynamic>>> getMembers(String groupId) {
    return _groupRepo.getGroupMembers(groupId);
  }

  // ─────────────────────────────────────────────
  // Role / Membership Management
  // ─────────────────────────────────────────────

  /// Change a member's role (e.g. 'member' → 'admin').
  /// Returns true on success.
  Future<bool> updateRole(String groupId, String memberId, String newRole) {
    return _groupRepo.updateMemberRole(groupId, memberId, newRole);
  }

  /// Remove a member from the group. Returns true on success.
  Future<bool> removeMember(String groupId, String memberId) {
    return _groupRepo.removeMember(groupId, memberId);
  }

  // ─────────────────────────────────────────────
  // Current User's Role
  // ─────────────────────────────────────────────

  /// The current user's role in [groupId], read from
  /// `groups/{groupId}/members/{currentUid}`.
  /// Defaults to 'member' when signed out, not a member, or on error.
  Future<String> getMyRole(String groupId) async {
    final uid = currentUserId;
    if (uid == null) return 'member';
    try {
      final doc = await _firestore
          .collection('groups')
          .doc(groupId)
          .collection('members')
          .doc(uid)
          .get();
      if (!doc.exists) return 'member';
      return doc.data()?['role'] as String? ?? 'member';
    } catch (_) {
      return 'member';
    }
  }

  /// Whether [role] is allowed to manage members
  /// (change roles / remove members).
  bool canManage(String role) => role == 'owner' || role == 'admin';
}
