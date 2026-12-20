import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'activity_store.dart';
import 'api_client.dart';

class PostComment {
  const PostComment({
    required this.id,
    required this.author,
    required this.text,
    this.myReaction,
    this.parentCommentId,
    this.reactions = const {},
  });

  final String id;
  final String author;
  final String text;
  final String? myReaction;
  final String? parentCommentId;
  final Map<String, int> reactions;

  PostComment copyWith({
    String? myReaction,
    Map<String, int>? reactions,
    bool clearMyReaction = false,
  }) => PostComment(
    id: id,
    author: author,
    text: text,
    myReaction: clearMyReaction ? null : (myReaction ?? this.myReaction),
    parentCommentId: parentCommentId,
    reactions: reactions ?? this.reactions,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'author': author,
    'text': text,
    'myReaction': myReaction,
    if (parentCommentId != null) 'parentCommentId': parentCommentId,
    'reactions': reactions,
  };

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
    id: json['id'] as String,
    author: json['author'] as String,
    text: json['text'] as String,
    myReaction: json['myReaction'] as String?,
    parentCommentId: json['parentCommentId'] as String?,
    reactions: (json['reactions'] as Map<String, dynamic>? ?? {}).map(
      (key, value) => MapEntry(key, value as int),
    ),
  );
}

class PostCommentStore extends ChangeNotifier {
  PostCommentStore._();

  static final instance = PostCommentStore._();
  static const _storageKey = 'post_comments_v1';

  final Map<String, List<PostComment>> _comments = {};
  final Set<String> _loaded = {};

  List<PostComment> commentsFor(String postId) =>
      List.unmodifiable(_comments[postId] ?? const <PostComment>[]);

  /// Roots and replies in thread order, with depth for display indentation.
  List<(PostComment, int)> threadFor(String postId) {
    final comments = commentsFor(postId);
    final ids = comments.map((comment) => comment.id).toSet();
    final children = <String?, List<PostComment>>{};
    for (final comment in comments) {
      final parent = ids.contains(comment.parentCommentId)
          ? comment.parentCommentId
          : null;
      (children[parent] ??= []).add(comment);
    }
    final visited = <String>{};
    final result = <(PostComment, int)>[];
    void append(PostComment comment, int depth) {
      if (!visited.add(comment.id)) return;
      result.add((comment, depth));
      for (final reply in children[comment.id] ?? const <PostComment>[]) {
        append(reply, depth + 1);
      }
    }

    for (final comment in children[null] ?? const <PostComment>[]) {
      append(comment, 0);
    }
    for (final comment in comments) {
      append(comment, 0);
    }
    return result;
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _comments
        ..clear()
        ..addAll(
          decoded.map(
            (postId, entries) => MapEntry(
              postId,
              (entries as List<dynamic>)
                  .map(
                    (entry) =>
                        PostComment.fromJson(entry as Map<String, dynamic>),
                  )
                  .toList(),
            ),
          ),
        );
      _loaded.addAll(_comments.keys);
      notifyListeners();
      return;
    }
    _comments
      ..clear()
      ..addAll({
        'sara-post': [
          const PostComment(
            id: 'sara-comment-1',
            author: 'Mariam Hassan',
            text: 'Love the warm color palette!',
            reactions: {'Love': 2},
          ),
          const PostComment(
            id: 'sara-comment-2',
            author: 'Omar Samir',
            text: 'Such a beautiful direction.',
            reactions: {'Appreciate': 1},
          ),
        ],
        'ahmed-post': [
          const PostComment(
            id: 'ahmed-comment-1',
            author: 'Layla Nabil',
            text: 'This sounds like an exciting opportunity!',
            reactions: {'Like': 1},
          ),
        ],
      });
    _loaded.addAll(_comments.keys);
    notifyListeners();
    await _persist();
  }

  Future<void> loadComments(String postId) async {
    if (_loaded.contains(postId) || !ApiClient.instance.isAuthenticated) return;
    try {
      final data = await ApiClient.instance.postComments(postId);
      final items = (data['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(_fromServer)
          .toList();
      _comments[postId] = items;
      _loaded.add(postId);
      notifyListeners();
      await _persist();
    } catch (_) {
      // Keep cached comments when offline.
    }
  }

  Future<bool> addComment({
    required String postId,
    required String text,
    String? postAuthor,
    String? parentCommentId,
  }) async {
    final value = text.trim();
    if (value.isEmpty) return false;
    try {
      if (ApiClient.instance.isAuthenticated && parentCommentId == null) {
        final data = await ApiClient.instance.addComment(postId, value);
        (_comments[postId] ??= []).add(_fromServer(data));
        notifyListeners();
        await _persist();
        return true;
      }
    } catch (_) {
      return false;
    }
    PostComment? parent;
    if (parentCommentId != null) {
      for (final comment in commentsFor(postId)) {
        if (comment.id == parentCommentId) {
          parent = comment;
          break;
        }
      }
      if (parent == null) return false;
    }
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('profile_name')?.trim();
    final author = name == null || name.isEmpty ? 'Hanna N.' : name;
    final id = 'comment-${DateTime.now().microsecondsSinceEpoch}';
    final comment = PostComment(
      id: id,
      author: author,
      text: value,
      parentCommentId: parentCommentId,
    );
    final entries = _comments[postId] ??= [];
    entries.add(comment);
    try {
      await _persist();
    } catch (_) {
      entries.removeWhere((item) => item.id == id);
      return false;
    }
    notifyListeners();
    ActivityStore.instance.add(
      id: id,
      actor: author,
      message: parent == null
          ? 'commented on this post: "${_short(value)}"'
          : 'replied to ${parent.author}: "${_short(value)}"',
      kind: parent == null ? 'comment' : 'comment_reply',
    );
    return true;
  }

  String _short(String value) =>
      value.length <= 60 ? value : '${value.substring(0, 57)}...';

  Future<void> setReaction({
    required String postId,
    String? postAuthor,
    required String commentId,
    required String reaction,
  }) async {
    final comments = _comments[postId];
    if (comments == null) return;
    final index = comments.indexWhere((comment) => comment.id == commentId);
    if (index < 0) return;
    if (ApiClient.instance.isAuthenticated) {
      final data = await ApiClient.instance.reactToComment(
        commentId,
        reaction.toLowerCase(),
      );
      final reactions = (data['reactions'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(_label(key), value as int));
      final mine = data['myReaction'] as String?;
      comments[index] = comments[index].copyWith(
        myReaction: mine == null ? null : _label(mine),
        reactions: reactions,
      );
    } else {
      final current = comments[index];
      final updated = Map<String, int>.from(current.reactions);
      final previous = current.myReaction;
      if (previous != null) {
        final left = (updated[previous] ?? 1) - 1;
        if (left <= 0) {
          updated.remove(previous);
        } else {
          updated[previous] = left;
        }
      }
      final next = previous == reaction ? null : reaction;
      if (next != null) updated[next] = (updated[next] ?? 0) + 1;
      comments[index] = current.copyWith(
        myReaction: next,
        reactions: updated,
        clearMyReaction: next == null,
      );
    }
    notifyListeners();
    await _persist();
  }

  PostComment _fromServer(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>?;
    final reactions = (json['reactions'] as Map<String, dynamic>? ?? {}).map(
      (key, value) => MapEntry(_label(key), value as int),
    );
    final mine = json['myReaction'] as String?;
    return PostComment(
      id: json['id'] as String,
      author: author?['name'] as String? ?? 'Unknown',
      text: json['body'] as String? ?? '',
      myReaction: mine == null ? null : _label(mine),
      parentCommentId: json['parentCommentId'] as String?,
      reactions: reactions,
    );
  }

  String _label(String value) =>
      value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);

  Future<void> clear() async {
    _comments.clear();
    _loaded.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(
      _storageKey,
      jsonEncode(
        _comments.map(
          (key, value) => MapEntry(
            key,
            value.map((comment) => comment.toJson()).toList(),
          ),
        ),
      ),
    );
    if (!saved) throw StateError('Could not save comments');
  }
}
