import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nita/data/forum/forum_repository.dart';
import 'package:nita/data/security/own_ids.dart';
import 'package:nita/models/forum_post_model.dart';

class ForumController extends ChangeNotifier {
  ForumController({ForumRepository? repository})
    : _repository = repository ?? const ForumRepository() {
    _load();
  }

  final ForumRepository _repository;
  final List<ForumPost> _posts = [];
  final Set<String> _ownPosts = {};
  final Set<String> _ownReplies = {};
  bool _loading = false;
  bool _disposed = false;

  List<ForumPost> get posts => List.unmodifiable(_posts);
  bool get loading => _loading;

  static bool editableAt(DateTime createdAt, DateTime now) =>
      now.difference(createdAt) <= const Duration(minutes: 15);

  Future<ForumPost?> addPost({
    required String authorName,
    required String message,
  }) async {
    final post = await _repository.createPost(
      authorName: authorName,
      message: message,
    );
    if (post != null) {
      await OwnIds.addPost(post.id);
      _ownPosts.add(post.id);
      _posts.insert(0, post);
      notifyListeners();
    }
    return post;
  }

  Future<ForumReply?> addReply({
    required String postId,
    required String authorName,
    required String message,
  }) async {
    final reply = await _repository.addReply(
      postId: postId,
      authorName: authorName,
      message: message,
    );
    if (reply != null) {
      await OwnIds.addReply(reply.id);
      _ownReplies.add(reply.id);
      final index = _posts.indexWhere((post) => post.id == postId);
      if (index >= 0) {
        _posts[index] = _posts[index].copyWith(
          replies: <ForumReply>[..._posts[index].replies, reply],
        );
        notifyListeners();
      }
    }
    return reply;
  }

  Future<void> toggleReaction(String targetId, String type) async {
    final postIndex = _posts.indexWhere((post) => post.id == targetId);
    if (postIndex < 0) return;
    final post = _posts[postIndex];
    final reactions = Map<String, int>.from(post.reactions);
    final userReactions = Set<String>.from(post.userReactions);
    if (userReactions.contains(type)) {
      userReactions.remove(type);
      reactions[type] = (reactions[type] ?? 1) - 1;
    } else {
      userReactions.add(type);
      reactions[type] = (reactions[type] ?? 0) + 1;
    }
    _posts[postIndex] = post.copyWith(
      reactions: reactions,
      userReactions: userReactions,
    );
    notifyListeners();
  }

  Future<bool> editPost({
    required String postId,
    required String message,
  }) async {
    if (message.trim().isEmpty || !isOwnPost(postId)) return false;
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index < 0) return false;
    _posts[index] = _posts[index].copyWith(message: message.trim());
    notifyListeners();
    return true;
  }

  Future<bool> deletePost(String postId) async {
    if (!isOwnPost(postId)) return false;
    _posts.removeWhere((post) => post.id == postId);
    await OwnIds.removePost(postId);
    _ownPosts.remove(postId);
    notifyListeners();
    return true;
  }

  Future<bool> editReply({
    required String postId,
    required String replyId,
    required String message,
  }) async {
    if (message.trim().isEmpty || !isOwnReply(replyId)) return false;
    final postIndex = _posts.indexWhere((post) => post.id == postId);
    if (postIndex < 0) return false;
    final post = _posts[postIndex];
    final index = post.replies.indexWhere((reply) => reply.id == replyId);
    if (index < 0) return false;
    final replies = List<ForumReply>.from(post.replies);
    replies[index] = replies[index].copyWith(message: message.trim());
    _posts[postIndex] = post.copyWith(replies: replies);
    notifyListeners();
    return true;
  }

  Future<bool> deleteReply({
    required String postId,
    required String replyId,
  }) async {
    if (!isOwnReply(replyId)) return false;
    final postIndex = _posts.indexWhere((post) => post.id == postId);
    if (postIndex < 0) return false;
    final post = _posts[postIndex];
    _posts[postIndex] = post.copyWith(
      replies: post.replies.where((reply) => reply.id != replyId).toList(),
    );
    await OwnIds.removeReply(replyId);
    _ownReplies.remove(replyId);
    notifyListeners();
    return true;
  }

  bool isOwnPost(String id) => _ownPosts.contains(id);

  bool isOwnReply(String id) => _ownReplies.contains(id);

  ForumController init() {
    _load();
    return this;
  }

  Future<void> _load() async {
    _loading = true;
    notifyListeners();
    final posts = await _repository.fetchPosts();
    _ownPosts
      ..clear()
      ..addAll(await OwnIds.loadPosts());
    _ownReplies
      ..clear()
      ..addAll(await OwnIds.loadReplies());
    final prefs = await SharedPreferences.getInstance();
    final gateName = prefs.getString('visitor_name')?.trim();
    if (gateName != null && gateName.isNotEmpty) {
      for (final post in posts) {
        if (post.authorName.toLowerCase() == gateName.toLowerCase()) {
          await OwnIds.addPost(post.id);
          _ownPosts.add(post.id);
        }
      }
    }
    _posts
      ..clear()
      ..addAll(posts);
    _loading = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
