import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'activity_store.dart';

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

  List<PostComment> commentsFor(String postId) =>
      List.unmodifiable(_comments[postId] ?? const <PostComment>[]);

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _comments
        ..clear()
        ..addAll(decoded.map((postId, entries) => MapEntry(
              postId,
              (entries as List<dynamic>)
                  .map((entry) =>
                      PostComment.fromJson(entry as Map<String, dynamic>))
                  .toList(),
            )));
      return;
    }

    _comments.addAll({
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
    await _persist();
  }

  Future<void> addComment({
    required String postId,
    required String postAuthor,
    required String text,
  }) async {
    final id = 'comment-${DateTime.now().microsecondsSinceEpoch}';
    (_comments[postId] ??= []).add(
      PostComment(id: id, author: 'Hanna N.', text: text),
    );
    notifyListeners();
    await _persist();
    ActivityStore.instance.add(
      id: id,
      actor: 'Hanna N.',
      message: 'commented on $postAuthor’s post: “${_short(text)}”',
      kind: 'comment',
    );
  }

  Future<void> setReaction({
    required String postId,
    required String postAuthor,
    required String commentId,
    required String reaction,
  }) async {
    final comments = _comments[postId];
    if (comments == null) return;
    final index = comments.indexWhere((comment) => comment.id == commentId);
    if (index < 0) return;

    final previous = comments[index];
    final nextReaction = previous.myReaction == reaction ? null : reaction;
    final counts = Map<String, int>.from(previous.reactions);
    if (previous.myReaction != null) {
      final count = (counts[previous.myReaction!] ?? 1) - 1;
      if (count <= 0) {
        counts.remove(previous.myReaction);
      } else {
        counts[previous.myReaction!] = count;
      }
    }
    if (nextReaction != null) {
      counts[nextReaction] = (counts[nextReaction] ?? 0) + 1;
    }
    comments[index] = previous.copyWith(
      myReaction: nextReaction,
      reactions: counts,
    );
    notifyListeners();
    await _persist();

    final notificationId = 'reaction-$commentId';
    if (nextReaction == null) {
      ActivityStore.instance.remove(notificationId);
    } else {
      ActivityStore.instance.add(
        id: notificationId,
        actor: 'Hanna N.',
        message:
            'reacted with $nextReaction to a comment on $postAuthor’s post.',
        kind: 'comment_reaction',
      );
    }
  }

  String _short(String value) =>
      value.length > 100 ? '${value.substring(0, 97)}…' : value;

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_comments.map((key, value) => MapEntry(
            key,
            value.map((comment) => comment.toJson()).toList(),
          ))),
    );
  }
}
