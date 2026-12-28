class ForumReactionRecord {
  final String targetId;
  final String reactionType;
  final String deviceId;

  const ForumReactionRecord({
    required this.targetId,
    required this.reactionType,
    this.deviceId = '',
  });
}
