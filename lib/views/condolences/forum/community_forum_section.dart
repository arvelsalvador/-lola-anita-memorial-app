import 'package:flutter/material.dart';
import 'package:nita/controllers/forum_controller.dart';
import 'package:nita/views/condolences/forum/forum_post_card.dart';

class CommunityForumSection extends StatelessWidget {
  final ForumController forumController;

  const CommunityForumSection({super.key, required this.forumController});

  @override
  Widget build(BuildContext context) => Column(
    children: forumController.posts
        .map(
          (post) => ForumPostCard(
            post: post,
            onViewLikers: (_) async => <String>[],
            onReactionTap: (type) =>
                forumController.toggleReaction(post.id, type),
            onReplyReactionTap: (_, _) {},
            onSendReply: (author, message, replyTo) => forumController.addReply(
              postId: post.id,
              authorName: author,
              message: message,
            ),
          ),
        )
        .toList(),
  );
}
