import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/user_model.dart';
import '../controllers/search_controller.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl    = TextEditingController();
  final _focus   = FocusNode();

  List<UserModel> _results  = [];
  List<Map<String, dynamic>> _groupResults = [];
  List<Map<String, dynamic>> _messageResults = [];
  bool _isLoading           = false;
  bool _hasSearched         = false;

  @override
  void initState() {
    super.initState();
    // Auto-focus keyboard on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _results = [];
        _groupResults = [];
        _messageResults = [];
        _hasSearched = false;
      });
      return;
    }
    setState(() => _isLoading = true);
    final results =
        await UserSearchController.instance.searchByUsername(query);

    // Groups: fetch a page and match client-side (names are short).
    var groups = <Map<String, dynamic>>[];
    try {
      final snap = await FirebaseFirestore.instance
          .collection('groups')
          .limit(100)
          .get();
      groups = snap.docs
          .where((d) =>
              (d.data()['name'] ?? '').toString().toLowerCase().contains(q))
          .map((d) => {'id': d.id, ...d.data()})
          .toList();
    } catch (_) {
      groups = [];
    }

    // Messages: recent group-chat messages, text matched client-side.
    // Message docs carry no groupId/channel fields — both are derived
    // from the document path (groups/{g}/channels/{c}/messages/{id}),
    // which also excludes DM messages (dms/{id}/messages/{id}).
    var messages = <Map<String, dynamic>>[];
    try {
      final snap = await FirebaseFirestore.instance
          .collectionGroup('messages')
          .orderBy('timestamp', descending: true)
          .limit(100)
          .get();
      messages = snap.docs
          .where((d) {
            final parts = d.reference.path.split('/');
            return parts.length == 6 &&
                parts[0] == 'groups' &&
                parts[2] == 'channels' &&
                (d.data()['text'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(q);
          })
          .take(15)
          .map((d) {
            final parts = d.reference.path.split('/');
            return {
              'id': d.id,
              'groupId': parts[1],
              'channel': parts[3],
              ...d.data(),
            };
          })
          .toList();
    } catch (_) {
      messages = [];
    }

    if (mounted) {
      setState(() {
        _results = results;
        _groupResults = groups;
        _messageResults = messages;
        _isLoading = false;
        _hasSearched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textSecondary),
          onPressed: () =>
          context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: Container(
          height: 42,
          decoration: BoxDecoration(
            color        : AppColors.surface,
            borderRadius : BorderRadius.circular(999),
            boxShadow    : AppColors.softShadow,
          ),
          child: TextField(
            controller : _ctrl,
            focusNode  : _focus,
            onChanged  : _search,
            style: const TextStyle(
                color      : AppColors.textPrimary,
                fontSize   : 14,
                fontFamily : 'Inter'),
            decoration: InputDecoration(
              hintText : 'Search people, groups, messages...',
              hintStyle: const TextStyle(
                  color: AppColors.textMuted, fontSize: 14, fontFamily: 'Inter'),
              prefixIcon: const Icon(Icons.search_rounded,
                  color: AppColors.textMuted, size: 20),
              suffixIcon: _ctrl.text.isNotEmpty
                  ? GestureDetector(
                onTap: () {
                  _ctrl.clear();
                  _search('');
                },
                child: const Icon(Icons.clear_rounded,
                    color: AppColors.textMuted, size: 18),
              )
                  : null,
              border         : InputBorder.none,
              contentPadding : const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
            ),
          ),
        ),
        actions: const [SizedBox(width: 12)],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.accent));
    }

    if (!_hasSearched) {
      return _buildIdleState();
    }

    if (_results.isEmpty && _groupResults.isEmpty && _messageResults.isEmpty) {
      return _buildEmptyState();
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        if (_results.isNotEmpty) ...[
          const _SectionHeader(title: 'People'),
          ..._results.map((u) => _UserTile(user: u)),
        ],
        if (_groupResults.isNotEmpty) ...[
          const _SectionHeader(title: 'Groups'),
          ..._groupResults.map((g) => _GroupTile(group: g)),
        ],
        if (_messageResults.isNotEmpty) ...[
          const _SectionHeader(title: 'Messages'),
          ..._messageResults.map((m) => _MessageTile(message: m)),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildIdleState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentSoft,
            ),
            child: const Icon(Icons.person_search_rounded,
                color: AppColors.accent, size: 32),
          ),
          const SizedBox(height: 16),
          const Text('Find People',
              style: TextStyle(
                  color      : AppColors.textPrimary,
                  fontSize   : 16,
                  fontWeight : FontWeight.w600,
                  fontFamily : 'Inter')),
          const SizedBox(height: 6),
          const Text('Search by @username to find and message people',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color      : AppColors.textMuted,
                  fontSize   : 13,
                  fontFamily : 'Inter')),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentSoft,
            ),
            child: const Icon(Icons.search_off_rounded,
                color: AppColors.accent, size: 32),
          ),
          const SizedBox(height: 16),
          const Text('No users found',
              style: TextStyle(
                  color      : AppColors.textPrimary,
                  fontSize   : 16,
                  fontWeight : FontWeight.w600,
                  fontFamily : 'Inter')),
          const SizedBox(height: 6),
          Text('No one found with "@${_ctrl.text.trim()}"',
              style: const TextStyle(
                  color      : AppColors.textMuted,
                  fontSize   : 13,
                  fontFamily : 'Inter')),
        ],
      ),
    );
  }
}

// ── User Tile ─────────────────────────────────────────────────────────────────

class _UserTile extends StatelessWidget {
  final UserModel user;
  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context) {
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';

    return Container(
      margin  : const EdgeInsets.only(bottom: 10),
      padding : const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color        : AppColors.surface,
        borderRadius : BorderRadius.circular(24),
        boxShadow    : AppColors.softShadow,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accentSoft,
              image: user.hasPhoto
                  ? DecorationImage(
                  image: NetworkImage(user.photoUrl),
                  fit  : BoxFit.cover)
                  : null,
            ),
            alignment: Alignment.center,
            child: !user.hasPhoto
                ? Text(initial,
                style: const TextStyle(
                    color      : AppColors.accent,
                    fontWeight : FontWeight.bold,
                    fontSize   : 18))
                : null,
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: const TextStyle(
                        color      : AppColors.textPrimary,
                        fontSize   : 14,
                        fontWeight : FontWeight.w600,
                        fontFamily : 'Inter')),
                const SizedBox(height: 2),
                Text('@${user.username}',
                    style: const TextStyle(
                        color      : AppColors.accent,
                        fontSize   : 12,
                        fontFamily : 'Inter')),
                if (user.jobRole.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(user.jobRole,
                      style: const TextStyle(
                          color      : AppColors.textMuted,
                          fontSize   : 11,
                          fontFamily : 'Inter')),
                ],
              ],
            ),
          ),

          // Actions
          Row(
            children: [
              // View Profile
              _ActionBtn(
                icon   : Icons.person_outline_rounded,
                color  : AppColors.textSecondary,
                onTap  : () => context.push(
                    '/profile/${user.id}'),
              ),
              const SizedBox(width: 8),
              // DM
              _ActionBtn(
                icon  : Icons.chat_bubble_outline_rounded,
                color : AppColors.accent,
                onTap : () => context.push(
                  '/dm/${user.id}',
                  extra: {
                    'otherUserName' : user.name,
                    'otherUserPhoto': user.photoUrl,
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData     icon;
  final Color        color;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap : onTap,
    child : Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color        : color.withValues(alpha: 0.1),
        shape        : BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 16),
    ),
  );
}
// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10, left: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
}

// ── Group Tile ────────────────────────────────────────────────────────────────

class _GroupTile extends StatelessWidget {
  final Map<String, dynamic> group;
  const _GroupTile({required this.group});

  @override
  Widget build(BuildContext context) {
    final name = (group['name'] ?? 'Group').toString();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'G';
    return GestureDetector(
      onTap: () => context.push('/group/${group['id']}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppColors.softShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                  Text(
                    (group['description'] ?? '').toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Message Tile ──────────────────────────────────────────────────────────────

class _MessageTile extends StatelessWidget {
  final Map<String, dynamic> message;
  const _MessageTile({required this.message});

  @override
  Widget build(BuildContext context) {
    final sender = (message['senderName'] ?? 'User').toString();
    final text = (message['text'] ?? '').toString();
    final channel = (message['channel'] ?? '').toString();
    final groupId = (message['groupId'] ?? '').toString();
    return GestureDetector(
      onTap: groupId.isEmpty || channel.isEmpty
          ? null
          : () => context.push('/chat/$groupId/$channel'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppColors.softShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.cardAlt,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: AppColors.textSecondary,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$sender · #$channel',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
