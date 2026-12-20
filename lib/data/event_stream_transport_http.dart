import 'package:http/http.dart' as http;

/// Native/desktop transport: a normal HTTP request whose body is streamed.
Stream<List<int>> openEventStream(
  Uri uri,
  Map<String, String> headers,
  http.Client client,
) async* {
  final request = http.Request('GET', uri)..headers.addAll(headers);
  final response = await client.send(request);
  if (response.statusCode >= 400) {
    throw http.ClientException(
      'Event stream failed (${response.statusCode})',
      uri,
    );
  }
  yield* response.stream;
}
