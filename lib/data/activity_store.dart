import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActivityNotification {
  const ActivityNotification({
    required this.id,
    required this.actor,
    required this.message,
    required this.kind,
    required this.createdAt,
    this.unread = true,
  });

  final String id;
  final String actor;
  final String message;
  final String kind;
  final DateTime createdAt;
  final bool unread;

  ActivityNotification copyWith({bool? unread}) => ActivityNotification(
    id: id,
    actor: actor,
    message: message,
    kind: kind,
    createdAt: createdAt,
    unread: unread ?? this.unread,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'actor': actor,
    'message': message,
    'kind': kind,
    'createdAt': createdAt.toIso8601String(),
    'unread': unread,
  };

  factory ActivityNotification.fromJson(Map<String, dynamic> json) =>
      ActivityNotification(
        id: json['id'] as String,
        actor: json['actor'] as String,
        message: json['message'] as String,
        kind: json['kind'] as String,
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        unread: json['unread'] as bool? ?? true,
      );

  /// Maps the server notification shape (`actor` card, `readAt`).
  factory ActivityNotification.fromServerJson(Map<String, dynamic> json) {
    final actor = json['actor'] as Map<String, dynamic>?;
    return ActivityNotification(
      id: json['id'] as String? ?? '',
      actor: actor?['name'] as String? ?? 'Workfolio',
      message: json['message'] as String? ?? '',
      kind: json['kind'] as String? ?? 'system',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      unread: json['readAt'] == null,
    );
  }
}

class ActivityStore {
  ActivityStore._();

  static final instance = ActivityStore._();
  static const _notificationsKey = 'activity_notifications_v1';
  static const _followsKey = 'followed_profiles';

  final ValueNotifier<List<ActivityNotification>> notifications = ValueNotifier(
    const [],
  );

  /// Unread count reported by the server, used for the top-bar badge.
  ///
  /// Local demo notifications never feed it; only notification pages and the
  /// realtime stream update it.
  final ValueNotifier<int> unreadCount = ValueNotifier(0);

  Set<String> _followedProfiles = {};
  final ValueNotifier<Set<String>> followedProfiles = ValueNotifier(const {});

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _followedProfiles = (prefs.getStringList(_followsKey) ?? []).toSet();
    followedProfiles.value = Set.unmodifiable(_followedProfiles);
    final stored = prefs.getStringList(_notificationsKey);
    if (stored == null) return;
    notifications.value = stored
        .map(
          (entry) => ActivityNotification.fromJson(
            jsonDecode(entry) as Map<String, dynamic>,
          ),
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  bool isFollowing(String profileName) =>
      _followedProfiles.contains(profileName);

  Future<void> setFollowing(String profileName, bool following) async {
    final prefs = await SharedPreferences.getInstance();
    if (following) {
      _followedProfiles.add(profileName);
      add(
        id: 'follow-$profileName',
        actor: 'Hanna N.',
        message: 'started following $profileName.',
        kind: 'follow',
      );
    } else {
      _followedProfiles.remove(profileName);
      remove('follow-$profileName');
    }
    followedProfiles.value = Set.unmodifiable(_followedProfiles);
    await prefs.setStringList(_followsKey, _followedProfiles.toList());
  }

  bool contains(String id) => notifications.value.any((item) => item.id == id);

  void replaceAll(List<ActivityNotification> items) {
    notifications.value = items;
  }

  void setServerUnread(int value) {
    unreadCount.value = value < 0 ? 0 : value;
  }

  /// Inserts a notification pushed by the events stream.
  void applyServerNotification(Map<String, dynamic> json) {
    final item = ActivityNotification.fromServerJson(json);
    if (item.id.isEmpty) return;
    notifications.value = [
      item,
      ...notifications.value.where((existing) => existing.id != item.id),
    ];
    if (item.unread) setServerUnread(unreadCount.value + 1);
  }

  void add({
    required String id,
    required String actor,
    required String message,
    required String kind,
  }) {
    final next = [
      ActivityNotification(
        id: id,
        actor: actor,
        message: message,
        kind: kind,
        createdAt: DateTime.now(),
      ),
      ...notifications.value.where((item) => item.id != id),
    ];
    notifications.value = next;
    _persist();
  }

  void remove(String id) {
    notifications.value = notifications.value
        .where((item) => item.id != id)
        .toList();
    _persist();
  }

  Future<void> markAllRead() async {
    notifications.value = notifications.value
        .map((item) => item.copyWith(unread: false))
        .toList();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _notificationsKey,
      notifications.value.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }
}
