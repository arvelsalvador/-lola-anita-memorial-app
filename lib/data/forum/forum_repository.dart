import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:nita/core/constants/supabase_config.dart';
import 'package:nita/models/forum_post_model.dart';
import 'package:nita/models/forum_reaction_record.dart';

class ForumRepository {
  const ForumRepository();

  static const _postsKey = 'memorial_db_posts_cache_v1';
  static const _repliesKey = 'memorial_local_replies_v1';

  Future<ForumPost?> createPost({
    required String authorName,
    required String message,
  }) async {
    final post = ForumPost(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      authorName: authorName,
      message: message,
      createdAt: DateTime.now(),
      pendingSync: false,
    );
    await _savePost(post);
    return post;
  }

  Future<ForumReply?> addReply({
    required String postId,
    required String authorName,
    required String message,
  }) async {
    final reply = ForumReply(
      id: 'reply-${DateTime.now().microsecondsSinceEpoch}',
      postId: postId,
      authorName: authorName,
      message: message,
      createdAt: DateTime.now(),
    );
    await _saveReply(postId, reply);
    return reply;
  }

  Future<List<ForumPost>> fetchPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_postsKey);
    if (raw == null) return [];
    final repliesRaw = prefs.getString(_repliesKey);
    final repliesMap = repliesRaw == null
        ? <String, dynamic>{}
        : jsonDecode(repliesRaw) as Map<String, dynamic>;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => _postFromJson(item as Map<String, dynamic>, repliesMap))
        .toList();
  }

  ForumPost? parsePostRecord(Map<String, dynamic> record) {
    final id = record['id']?.toString();
    final message = record['message']?.toString().trim();
    final name = record['name']?.toString() ?? 'Anonymous';
    if (id == null || id.isEmpty || message == null || message.isEmpty) {
      return null;
    }
    final created = DateTime.tryParse(record['created_at']?.toString() ?? '');
    return ForumPost(
      id: id,
      authorName: name,
      message: message,
      createdAt: created ?? DateTime.now(),
    );
  }

  ForumReply? parseReplyRecord(Map<String, dynamic> record) {
    final id = record['id']?.toString();
    final postId = record['post_id']?.toString();
    final message = record['message']?.toString().trim();
    if (id == null ||
        id.isEmpty ||
        postId == null ||
        postId.isEmpty ||
        message == null ||
        message.isEmpty) {
      return null;
    }
    final created = DateTime.tryParse(record['created_at']?.toString() ?? '');
    return ForumReply(
      id: id,
      postId: postId,
      authorName: record['author_name']?.toString() ?? 'Anonymous',
      message: message,
      createdAt: created ?? DateTime.now(),
    );
  }

  ForumReactionRecord? parseReactionRecord(Map<String, dynamic> record) {
    final targetId = record['target_id']?.toString();
    final reactionType = record['reaction_type']?.toString();
    if (targetId == null ||
        targetId.isEmpty ||
        reactionType == null ||
        reactionType.isEmpty) {
      return null;
    }
    return ForumReactionRecord(
      targetId: targetId,
      reactionType: reactionType,
      deviceId: record['device_id']?.toString() ?? '',
    );
  }

  Future<Map<String, int>> fetchReactionCounts() async =>
      SupabaseConfig.isInitialized ? <String, int>{} : <String, int>{};

  Future<bool> addReactionRemote({
    required String targetId,
    required String reactionType,
    required String deviceId,
  }) async =>
      targetId.isNotEmpty &&
      reactionType.isNotEmpty &&
      deviceId.isNotEmpty &&
      SupabaseConfig.isInitialized;

  Future<bool> removeReactionRemote({
    required String targetId,
    required String reactionType,
    required String deviceId,
  }) async =>
      targetId.isNotEmpty &&
      reactionType.isNotEmpty &&
      deviceId.isNotEmpty &&
      SupabaseConfig.isInitialized;

  Future<int?> fetchReactionCountFor(String targetId) async =>
      SupabaseConfig.isInitialized ? 0 : null;

  Future<List<String>> fetchLikerNames(String targetId) async =>
      targetId.isEmpty || !SupabaseConfig.isInitialized
      ? <String>[]
      : <String>[];

  Future<void> finalizeLocalPost(String tempId, String realId) async {
    final prefs = await SharedPreferences.getInstance();
    final repliesRaw = prefs.getString(_repliesKey);
    if (repliesRaw != null) {
      final replies = jsonDecode(repliesRaw) as Map<String, dynamic>;
      final moved = replies.remove(tempId);
      if (moved != null) replies[realId] = moved;
      await prefs.setString(_repliesKey, jsonEncode(replies));
    }
    final postsRaw = prefs.getString(_postsKey);
    if (postsRaw != null) {
      final posts = jsonDecode(postsRaw) as List<dynamic>;
      await prefs.setString(
        _postsKey,
        jsonEncode(
          posts
              .where((post) => (post as Map<String, dynamic>)['id'] != tempId)
              .toList(),
        ),
      );
    }
  }

  Future<void> removeLocalPost(String tempId) async {
    final prefs = await SharedPreferences.getInstance();
    final postsRaw = prefs.getString(_postsKey);
    if (postsRaw != null) {
      final posts = jsonDecode(postsRaw) as List<dynamic>;
      await prefs.setString(
        _postsKey,
        jsonEncode(
          posts
              .where((post) => (post as Map<String, dynamic>)['id'] != tempId)
              .toList(),
        ),
      );
    }
  }

  Future<void> _savePost(ForumPost post) async {
    final prefs = await SharedPreferences.getInstance();
    final posts = await fetchPosts();
    await prefs.setString(
      _postsKey,
      jsonEncode([post.toJson(), ...posts.map((p) => p.toJson())]),
    );
  }

  Future<void> _saveReply(String postId, ForumReply reply) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_repliesKey);
    final map = raw == null
        ? <String, dynamic>{}
        : jsonDecode(raw) as Map<String, dynamic>;
    final replies = (map[postId] as List<dynamic>? ?? <dynamic>[])
        .cast<Map<String, dynamic>>();
    replies.add(reply.toJson());
    map[postId] = replies;
    await prefs.setString(_repliesKey, jsonEncode(map));

    final posts = await fetchPosts();
    final index = posts.indexWhere((post) => post.id == postId);
    if (index >= 0) {
      final updated = posts[index].copyWith(
        replies: <ForumReply>[...posts[index].replies, reply],
      );
      posts[index] = updated;
      await prefs.setString(
        _postsKey,
        jsonEncode(posts.map((post) => post.toJson()).toList()),
      );
    }
  }

  ForumPost _postFromJson(
    Map<String, dynamic> json,
    Map<String, dynamic> repliesMap,
  ) {
    final replies = (repliesMap[json['id']] as List<dynamic>? ?? <dynamic>[])
        .cast<Map<String, dynamic>>()
        .map(
          (item) => ForumReply(
            id: item['id'].toString(),
            postId: item['post_id'].toString(),
            authorName: item['author_name'].toString(),
            message: item['message'].toString(),
            createdAt:
                DateTime.tryParse(item['created_at'].toString()) ??
                DateTime.now(),
            pendingSync: item['pending_sync'] == true,
          ),
        )
        .toList();
    return ForumPost(
      id: json['id'].toString(),
      authorName: json['name']?.toString() ?? 'Anonymous',
      message: json['message'].toString(),
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      pendingSync: json['pending_sync'] == true,
      replies: replies,
    );
  }
}
