import 'package:flutter/foundation.dart';

import 'api_client.dart';

class FeedPost {
  const FeedPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorHeadline,
    required this.body,
    required this.kind,
    required this.tags,
    required this.createdAt,
    required this.likes,
    required this.comments,
    required this.reposts,
    required this.liked,
    required this.saved,
    required this.reposted,
    required this.interested,
    this.imageKey,
    this.repostAuthor,
    this.repostBody,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String authorHeadline;
  final String body;
  final String kind;
  final List<String> tags;
  final DateTime createdAt;
  final int likes;
  final int comments;
  final int reposts;
  final bool liked;
  final bool saved;
  final bool reposted;
  final bool interested;
  final String? imageKey;
  final String? repostAuthor;
  final String? repostBody;

  String get initials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'W';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  String get displayBody => repostBody ?? body;

  FeedPost copyWith({
    int? likes,
    int? comments,
    int? reposts,
    bool? liked,
    bool? saved,
    bool? reposted,
    bool? interested,
  }) => FeedPost(
    id: id,
    authorId: authorId,
    authorName: authorName,
    authorHeadline: authorHeadline,
    body: body,
    kind: kind,
    tags: tags,
    createdAt: createdAt,
    likes: likes ?? this.likes,
    comments: comments ?? this.comments,
    reposts: reposts ?? this.reposts,
    liked: liked ?? this.liked,
    saved: saved ?? this.saved,
    reposted: reposted ?? this.reposted,
    interested: interested ?? this.interested,
    imageKey: imageKey,
    repostAuthor: repostAuthor,
    repostBody: repostBody,
  );

  factory FeedPost.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>? ?? const {};
    final counts = json['counts'] as Map<String, dynamic>? ?? const {};
    final viewer = json['viewer'] as Map<String, dynamic>? ?? const {};
    final repostOf = json['repostOf'] as Map<String, dynamic>?;
    final repostAuthor = repostOf?['author'] as Map<String, dynamic>?;
    return FeedPost(
      id: json['id'] as String,
      authorId: json['authorId'] as String? ?? author['id'] as String? ?? '',
      authorName: author['name'] as String? ?? 'Unknown',
      authorHeadline: author['headline'] as String? ?? '',
      body: json['body'] as String? ?? '',
      kind: json['kind'] as String? ?? 'text',
      tags: (json['tags'] as List<dynamic>? ?? const []).cast<String>(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      likes: counts['likes'] as int? ?? 0,
      comments: counts['comments'] as int? ?? 0,
      reposts: counts['reposts'] as int? ?? 0,
      liked: viewer['liked'] as bool? ?? false,
      saved: viewer['saved'] as bool? ?? false,
      reposted: viewer['reposted'] as bool? ?? false,
      interested: viewer['interested'] as bool? ?? false,
      imageKey: json['imageKey'] as String?,
      repostAuthor: repostAuthor?['name'] as String?,
      repostBody: repostOf?['body'] as String?,
    );
  }
}

class FeedStore extends ChangeNotifier {
  FeedStore._();

  static final instance = FeedStore._();

  List<FeedPost> posts = const [];
  bool loading = false;
  String? error;
  String? nextCursor;
  int _generation = 0;

  /// Bumped when the realtime stream reports activity on one of my posts so
  /// the feed can refresh while it is open.
  final ValueNotifier<int> realtimeRevision = ValueNotifier(0);

  void applyRealtimeNotification(Map<String, dynamic> data) {
    if (data['targetType'] == 'post') realtimeRevision.value++;
  }

  Future<void> load({
    bool refresh = false,
    String? filter,
    String? q,
  }) async {
    final generation = ++_generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data = await ApiClient.instance.feed(
        cursor: refresh ? null : nextCursor,
        filter: filter,
        q: q,
      );
      if (generation != _generation) return;
      final items = (data['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(FeedPost.fromJson)
          .toList();
      posts = refresh || nextCursor == null ? items : [...posts, ...items];
      nextCursor = data['nextCursor'] as String?;
    } on ApiException catch (exception) {
      if (generation == _generation) error = exception.message;
    } catch (_) {
      if (generation == _generation) error = 'Could not load the feed.';
    } finally {
      if (generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  FeedPost? byId(String id) {
    for (final post in posts) {
      if (post.id == id) return post;
    }
    return null;
  }

  void _replace(String id, FeedPost Function(FeedPost post) update) {
    posts = [
      for (final post in posts) if (post.id == id) update(post) else post,
    ];
    notifyListeners();
  }

  Future<void> toggleLike(FeedPost post) async {
    final data = await ApiClient.instance.togglePostLike(post.id);
    _replace(
      post.id,
      (item) => item.copyWith(
        liked: data['liked'] as bool? ?? !item.liked,
        likes: data['likes'] as int? ?? item.likes,
      ),
    );
  }

  Future<void> toggleSave(FeedPost post) async {
    final data = await ApiClient.instance.togglePostSave(post.id);
    _replace(
      post.id,
      (item) => item.copyWith(saved: data['saved'] as bool? ?? !item.saved),
    );
  }

  Future<void> toggleRepost(FeedPost post) async {
    final data = await ApiClient.instance.togglePostRepost(post.id);
    final reposted = data['reposted'] as bool? ?? !post.reposted;
    _replace(
      post.id,
      (item) => item.copyWith(
        reposted: reposted,
        reposts: item.reposts + (reposted ? 1 : -1),
      ),
    );
  }

  Future<void> toggleInterest(FeedPost post) async {
    final data = await ApiClient.instance.togglePostInterest(post.id);
    _replace(
      post.id,
      (item) => item.copyWith(
        interested: data['interested'] as bool? ?? !item.interested,
      ),
    );
  }

  Future<void> report(FeedPost post, String reason) async {
    await ApiClient.instance.reportPost(post.id, reason);
  }

  void clear() {
    _generation++;
    posts = const [];
    nextCursor = null;
    error = null;
    loading = false;
    realtimeRevision.value = 0;
    notifyListeners();
  }
}
