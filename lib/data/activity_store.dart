import 'package:flutter/foundation.dart';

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

/// In-memory notification state fed by `/notifications` and the events stream.
///
/// Nothing here is persisted: the server is the source of truth.
class ActivityStore {
  ActivityStore._();

  static final instance = ActivityStore._();

  final ValueNotifier<List<ActivityNotification>> notifications = ValueNotifier(
    const [],
  );

  /// Unread count reported by the server, used for the top-bar badge.
  final ValueNotifier<int> unreadCount = ValueNotifier(0);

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
    notifications.value = [
      ActivityNotification(
        id: id,
        actor: actor,
        message: message,
        kind: kind,
        createdAt: DateTime.now(),
      ),
      ...notifications.value.where((item) => item.id != id),
    ];
  }

  void remove(String id) {
    notifications.value = notifications.value
        .where((item) => item.id != id)
        .toList();
  }

  void markAllRead() {
    notifications.value = notifications.value
        .map((item) => item.copyWith(unread: false))
        .toList();
  }

  void clear() {
    notifications.value = const [];
    unreadCount.value = 0;
  }
}
