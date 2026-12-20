import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'activity_store.dart';
import 'api_client.dart';
import 'feed_store.dart';
import 'message_store.dart';

/// One server-sent event: `connected`, `notification`, `message` or `ping`.
@immutable
class RealtimeEvent {
  const RealtimeEvent(
    this.event, {
    this.id = '',
    this.data = const {},
    this.rawData = '',
  });

  final String event;
  final String id;
  final Map<String, dynamic> data;
  final String rawData;
}

Map<String, dynamic> _decodeEventData(String raw) {
  if (raw.isEmpty) return const {};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    return {'data': decoded};
  } on FormatException {
    return {'data': raw};
  }
}

/// Parses SSE frames from raw response bytes.
///
/// Handles frames split across chunks, comments, multi-line `data` and the
/// default `message` event name. The server sends `connected`, `notification`,
/// `message` and `ping`, but unknown events are forwarded too.
Stream<RealtimeEvent> parseEventStream(Stream<List<int>> source) async* {
  var event = 'message';
  var id = '';
  final data = <String>[];

  void reset() {
    event = 'message';
    id = '';
    data.clear();
  }

  await for (final line
      in source.transform(utf8.decoder).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (data.isNotEmpty || event != 'message') {
        final raw = data.join('\n');
        yield RealtimeEvent(
          event,
          id: id,
          data: _decodeEventData(raw),
          rawData: raw,
        );
      }
      reset();
      continue;
    }
    if (line.startsWith(':')) continue;
    final colon = line.indexOf(':');
    final field = colon < 0 ? line : line.substring(0, colon);
    var value = colon < 0 ? '' : line.substring(colon + 1);
    if (value.startsWith(' ')) value = value.substring(1);
    switch (field) {
      case 'event':
        event = value;
      case 'data':
        data.add(value);
      case 'id':
        id = value;
    }
  }
  if (data.isNotEmpty || event != 'message') {
    final raw = data.join('\n');
    yield RealtimeEvent(
      event,
      id: id,
      data: _decodeEventData(raw),
      rawData: raw,
    );
  }
}

/// Keeps the `/api/v1/events` SSE stream alive for the signed-in session.
///
/// The transport is injectable so tests feed a stream instead of the network.
/// Reconnects with exponential backoff from [start]'s retry settings.
class RealtimeService {
  RealtimeService._();

  static final instance = RealtimeService._();

  final _events = StreamController<RealtimeEvent>.broadcast();
  final connected = ValueNotifier<bool>(false);

  Stream<RealtimeEvent> get events => _events.stream;

  StreamSubscription<RealtimeEvent>? _subscription;
  Timer? _retryTimer;
  Stream<List<int>> Function()? _opener;
  Duration _initialRetry = const Duration(seconds: 1);
  Duration _maxRetry = const Duration(seconds: 30);
  bool _running = false;
  int _attempt = 0;

  /// Number of reconnect timers fired since [start]; useful in diagnostics.
  int reconnectAttempts = 0;

  void start({
    Stream<List<int>> Function()? opener,
    Duration initialRetry = const Duration(seconds: 1),
    Duration maxRetry = const Duration(seconds: 30),
  }) {
    if (_running) return;
    _opener = opener;
    _initialRetry = initialRetry;
    _maxRetry = maxRetry;
    _attempt = 0;
    reconnectAttempts = 0;
    _running = true;
    _connect();
  }

  void _connect() {
    if (!_running) return;
    final opener = _opener ?? ApiClient.instance.openEvents;
    _subscription = parseEventStream(opener()).listen(
      _handleEvent,
      onError: (Object _) => _scheduleReconnect(),
      onDone: _scheduleReconnect,
      cancelOnError: true,
    );
  }

  void _handleEvent(RealtimeEvent event) {
    _attempt = 0;
    if (event.event == 'connected') connected.value = true;
    switch (event.event) {
      case 'notification':
        ActivityStore.instance.applyServerNotification(event.data);
        FeedStore.instance.applyRealtimeNotification(event.data);
      case 'message':
        MessageInboxStore.instance.applyServerEvent(event.data);
    }
    if (!_events.isClosed) _events.add(event);
  }

  void _scheduleReconnect() {
    _subscription?.cancel();
    _subscription = null;
    connected.value = false;
    if (!_running || (_retryTimer?.isActive ?? false)) return;
    final delay = Duration(
      milliseconds: math.min(
        _maxRetry.inMilliseconds,
        _initialRetry.inMilliseconds * (1 << math.min(_attempt, 10)),
      ),
    );
    _attempt++;
    reconnectAttempts++;
    _retryTimer = Timer(delay, _connect);
  }

  void stop() {
    _running = false;
    _retryTimer?.cancel();
    _retryTimer = null;
    _subscription?.cancel();
    _subscription = null;
    connected.value = false;
  }
}
