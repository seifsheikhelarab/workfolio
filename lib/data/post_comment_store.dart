import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

class PostComment {
  const PostComment({
    required this.id,
    required this.author,
    required this.text,
    this.myReaction,
    this.reactions = const {},
  });

  final String id;
  final String author;
  final String text;
  final String? myReaction;
  final Map<String, int> reactions;

  PostComment copyWith({String? myReaction, Map<String, int>? reactions}) =>
      PostComment(
        id: id,
        author: author,
        text: text,
        myReaction: myReaction,
        reactions: reactions ?? this.reactions,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'author': author,
    'text': text,
    'myReaction': myReaction,
    'reactions': reactions,
  };

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
    id: json['id'] as String,
    author: json['author'] as String,
    text: json['text'] as String,
    myReaction: json['myReaction'] as String?,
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

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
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
  }

  Future<void> loadComments(String postId) async {
    if (_loaded.contains(postId)) return;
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

  Future<void> addComment({
    required String postId,
    required String text,
  }) async {
    final data = await ApiClient.instance.addComment(postId, text);
    (_comments[postId] ??= []).add(_fromServer(data));
    notifyListeners();
    await _persist();
  }

  Future<void> setReaction({
    required String postId,
    required String commentId,
    required String reaction,
  }) async {
    final data = await ApiClient.instance.reactToComment(
      commentId,
      reaction.toLowerCase(),
    );
    final comments = _comments[postId];
    if (comments == null) return;
    final index = comments.indexWhere((comment) => comment.id == commentId);
    if (index < 0) return;

    final reactions = (data['reactions'] as Map<String, dynamic>? ?? {})
        .map((key, value) => MapEntry(_label(key), value as int));
    final mine = data['myReaction'] as String?;
    comments[index] = comments[index].copyWith(
      myReaction: mine == null ? null : _label(mine),
      reactions: reactions,
    );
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
    await prefs.setString(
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
  }
}
