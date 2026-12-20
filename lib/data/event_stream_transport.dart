import 'package:http/http.dart' as http;

import 'event_stream_transport_http.dart'
    if (dart.library.js_interop) 'event_stream_transport_web.dart'
    as platform;

/// Opens the SSE response body for [uri].
///
/// Native builds use [http.Client.send]; web builds use `package:web` fetch so
/// the bearer Authorization header can be sent (EventSource cannot).
Stream<List<int>> openEventStream(
  Uri uri,
  Map<String, String> headers,
  http.Client client,
) => platform.openEventStream(uri, headers, client);
