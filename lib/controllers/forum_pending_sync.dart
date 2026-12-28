import 'package:nita/models/forum_post_model.dart';

class ForumPendingSync {
  static List<ForumPost> merge(
    List<ForumPost> previous,
    List<ForumPost> fetched,
  ) {
    final result = <ForumPost>[];
    for (final post in previous.where((post) => post.pendingSync)) {
      final landed = fetched.any(
        (f) => f.message == post.message && f.authorName == post.authorName,
      );
      if (!landed) result.add(post);
    }

    for (final post in fetched) {
      ForumPost? old;
      for (final candidate in previous) {
        if (candidate.id == post.id) {
          old = candidate;
          break;
        }
      }
      if (old == null) {
        result.add(post);
        continue;
      }
      final pendingReplyIds = old.replies
          .where((r) => r.pendingSync)
          .map((r) => r.id)
          .toSet();
      final replies = post.replies
          .where((reply) => !pendingReplyIds.contains(reply.id))
          .toList();
      result.add(post.copyWith(replies: replies));
    }
    return result;
  }
}
