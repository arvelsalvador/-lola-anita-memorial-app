class ForumReply {
  final String id;
  final String postId;
  final String authorName;
  final String message;
  final DateTime createdAt;
  final String? replyToName;
  final bool pendingSync;
  final Map<String, int> reactions;
  final Set<String> userReactions;

  const ForumReply({
    required this.id,
    required this.postId,
    required this.authorName,
    required this.message,
    required this.createdAt,
    this.replyToName,
    this.pendingSync = false,
    this.reactions = const {'heart': 0},
    this.userReactions = const <String>{},
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'post_id': postId,
    'author_name': authorName,
    'message': message,
    'created_at': createdAt.toIso8601String(),
    'reply_to_name': replyToName,
    'pending_sync': pendingSync,
    'reactions': reactions,
    'user_reactions': userReactions.toList(),
  };

  ForumReply copyWith({
    String? message,
    bool? pendingSync,
    Map<String, int>? reactions,
    Set<String>? userReactions,
  }) => ForumReply(
    id: id,
    postId: postId,
    authorName: authorName,
    message: message ?? this.message,
    createdAt: createdAt,
    replyToName: replyToName,
    pendingSync: pendingSync ?? this.pendingSync,
    reactions: reactions ?? this.reactions,
    userReactions: userReactions ?? this.userReactions,
  );
}

class ForumPost {
  final String id;
  final String authorName;
  final String message;
  final DateTime createdAt;
  final List<ForumReply> replies;
  final bool pendingSync;
  final Map<String, int> reactions;
  final Set<String> userReactions;

  const ForumPost({
    required this.id,
    required this.authorName,
    required this.message,
    required this.createdAt,
    this.replies = const [],
    this.pendingSync = false,
    this.reactions = const {'heart': 0},
    this.userReactions = const <String>{},
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': authorName,
    'message': message,
    'created_at': createdAt.toIso8601String(),
    'pending_sync': pendingSync,
    'replies': replies.map((reply) => reply.toJson()).toList(),
    'reactions': reactions,
    'user_reactions': userReactions.toList(),
  };

  ForumPost copyWith({
    String? message,
    List<ForumReply>? replies,
    bool? pendingSync,
    Map<String, int>? reactions,
    Set<String>? userReactions,
  }) => ForumPost(
    id: id,
    authorName: authorName,
    message: message ?? this.message,
    createdAt: createdAt,
    replies: replies ?? this.replies,
    pendingSync: pendingSync ?? this.pendingSync,
    reactions: reactions ?? this.reactions,
    userReactions: userReactions ?? this.userReactions,
  );
}
