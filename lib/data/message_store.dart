import 'package:flutter/foundation.dart';

/// Latest realtime message pushed by the events stream.
///
/// The messages screen listens to [lastMessage] so an open thread can append
/// incoming messages without polling the API.
class MessageInboxStore {
  MessageInboxStore._();

  static final instance = MessageInboxStore._();

  final ValueNotifier<Map<String, dynamic>?> lastMessage = ValueNotifier(null);

  void applyServerEvent(Map<String, dynamic> data) {
    lastMessage.value = Map.unmodifiable(data);
  }

  void clear() => lastMessage.value = null;
}
