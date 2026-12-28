import 'package:flutter/material.dart';
import 'package:nita/models/forum_post_model.dart';

typedef ForumSendReply =
    Future<ForumReply?> Function(
      String author,
      String message,
      String? replyTo,
    );

class ForumPostCard extends StatefulWidget {
  final ForumPost post;
  final Future<List<String>> Function(String) onViewLikers;
  final ValueChanged<String> onReactionTap;
  final void Function(dynamic, dynamic) onReplyReactionTap;
  final ForumSendReply onSendReply;
  final bool isPostOwn;
  final bool canEditPost;
  final Future<bool> Function()? onDeletePost;

  const ForumPostCard({
    super.key,
    required this.post,
    required this.onViewLikers,
    required this.onReactionTap,
    required this.onReplyReactionTap,
    required this.onSendReply,
    this.isPostOwn = false,
    this.canEditPost = false,
    this.onDeletePost,
  });

  @override
  State<ForumPostCard> createState() => _ForumPostCardState();
}

class _ForumPostCardState extends State<ForumPostCard> {
  bool _expanded = false;
  bool _composerOpen = false;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final replies = widget.post.replies
        .where((reply) => reply.replyToName == null)
        .toList();
    final preview = _expanded
        ? replies
        : replies.take(replies.length > 2 ? 2 : replies.length).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.post.authorName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                PopupMenuButton<String>(
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'report', child: Text('Report')),
                    PopupMenuItem(value: 'copy', child: Text('Copy text')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(widget.post.message),
            const SizedBox(height: 10),
            Row(
              children: [
                TextButton(
                  onPressed: () => widget.onReactionTap('heart'),
                  child: Text('Heart ${widget.post.reactions['heart'] ?? 0}'),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => _composerOpen = !_composerOpen),
                  child: Text('${widget.post.replies.length} replies'),
                ),
              ],
            ),
            for (final reply in preview)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reply.authorName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(reply.message),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'report', child: Text('Report')),
                        PopupMenuItem(value: 'copy', child: Text('Copy text')),
                      ],
                    ),
                  ],
                ),
              ),
            if (replies.length > 2 && !_expanded)
              TextButton(
                onPressed: () => setState(() => _expanded = true),
                child: const Text('See more'),
              ),
            if (_composerOpen)
              TextField(
                controller: _controller,
                onSubmitted: (value) async {
                  await widget.onSendReply('Guest', value, null);
                  _controller.clear();
                },
              ),
          ],
        ),
      ),
    );
  }
}
