import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flowva/core/constants/app_colors.dart';
import 'package:flowva/core/theme/app_text_styles.dart';
import 'package:flowva/data/models/comment_model.dart';
import 'package:flowva/data/models/post_model.dart';
import 'package:flowva/data/repositories/post_repository.dart';
import 'package:flowva/features/feed/widgets/comment_tile.dart';
import 'package:flowva/features/feed/widgets/post_card.dart';

class PostDetailScreen extends StatefulWidget {
  final String groupId;
  final String postId;

  const PostDetailScreen({
    super.key,
    required this.groupId,
    required this.postId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _isPosting = false;

  DocumentReference<Map<String, dynamic>> get _postRef => FirebaseFirestore
      .instance
      .collection('groups')
      .doc(widget.groupId)
      .collection('posts')
      .doc(widget.postId);

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _isPosting) return;

    setState(() => _isPosting = true);
    try {
      final ok = await PostRepository.instance.addComment(
        widget.groupId,
        widget.postId,
        text,
      );
      if (!mounted) return;
      if (ok) {
        _commentController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to post comment.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Post', style: AppTextStyles.headlineSmall),
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textSecondary),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _postRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Something went wrong.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontFamily: 'Inter',
                ),
              ),
            );
          }
          final doc = snapshot.data;
          if (doc == null || !doc.exists) {
            return const Center(
              child: Text(
                'Post not found.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  fontFamily: 'Inter',
                ),
              ),
            );
          }

          final post = PostModel.fromFirestore(doc);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: PostCard(post: post, groupId: widget.groupId),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text('Comments', style: AppTextStyles.headlineSmall),
              ),
              Expanded(
                child: StreamBuilder<List<CommentModel>>(
                  stream: PostRepository.instance.getComments(
                    widget.groupId,
                    widget.postId,
                  ),
                  builder: (context, commentSnap) {
                    if (commentSnap.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      );
                    }
                    if (commentSnap.hasError) {
                      return const Center(
                        child: Text(
                          'Failed to load comments.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontFamily: 'Inter',
                          ),
                        ),
                      );
                    }
                    final comments = commentSnap.data ?? [];
                    if (comments.isEmpty) {
                      return const Center(
                        child: Text(
                          'No comments yet',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                            fontFamily: 'Inter',
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: comments.length,
                      itemBuilder: (context, index) =>
                          CommentTile(comment: comments[index]),
                    );
                  },
                ),
              ),
              _buildInputBar(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.background,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: AppColors.softShadow,
                ),
                child: TextField(
                  controller: _commentController,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontFamily: 'Inter',
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Write a comment...',
                    hintStyle: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                      fontFamily: 'Inter',
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  onSubmitted: (_) => _sendComment(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _isPosting ? null : _sendComment,
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.ink,
                  shape: BoxShape.circle,
                ),
                child: _isPosting
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
