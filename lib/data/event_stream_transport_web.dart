import 'dart:async';
import 'dart:js_interop';

import 'package:http/http.dart' as http;
import 'package:web/web.dart' as web;

/// Web transport: `fetch` keeps the Authorization header, unlike EventSource.
Stream<List<int>> openEventStream(
  Uri uri,
  Map<String, String> headers,
  http.Client client,
) {
  final controller = StreamController<List<int>>();

  Future<void> pump() async {
    try {
      final requestHeaders = web.Headers();
      headers.forEach((key, value) => requestHeaders.set(key, value));
      final response = await web.window
          .fetch(
            uri.toString().toJS,
            web.RequestInit(headers: requestHeaders, cache: 'no-store'),
          )
          .toDart;
      if (!response.ok) {
        throw http.ClientException(
          'Event stream failed (${response.status})',
          uri,
        );
      }
      final body = response.body;
      if (body == null) return;
      final reader = body.getReader() as web.ReadableStreamDefaultReader;
      while (true) {
        final chunk = await reader.read().toDart;
        if (chunk.done) break;
        final value = chunk.value;
        if (value == null) continue;
        controller.add((value as JSUint8Array).toDart);
      }
    } catch (error, stackTrace) {
      controller.addError(error, stackTrace);
    } finally {
      await controller.close();
    }
  }

  unawaited(pump());
  return controller.stream;
}
