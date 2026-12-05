import 'package:flutter/material.dart';
import 'members_screen.dart';

/// GroupMembersScreen — route-level wrapper for the group members list
/// (route: '/group/:groupId/members').
///
/// The complete members UI (search, role filters, role management,
/// remove member, invite sheet) already lives in [MembersScreen],
/// which takes the same `groupId`. This wrapper exists only so the
/// router has a dedicated screen name for the group-scoped route —
/// it adds no UI of its own and simply delegates to [MembersScreen].
class GroupMembersScreen extends StatelessWidget {
  final String groupId;

  const GroupMembersScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context) {
    return MembersScreen(groupId: groupId);
  }
}
