// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

/// A file selected through the browser's native file input.
class PickedWebFile {
  const PickedWebFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Opens the browser file picker, or returns null on platforms without one.
///
/// An empty list means the user cancelled. The input is attached to the
/// document because some browsers ignore clicks on detached file inputs.
Future<List<PickedWebFile>?> pickWebFiles({
  required bool imagesOnly,
  bool multiple = false,
  String? accept,
}) async {
  final input = html.FileUploadInputElement()
    ..multiple = multiple
    ..accept =
        accept ??
        (imagesOnly ? 'image/png,image/jpeg,image/webp,image/gif' : '');
  input.style.display = 'none';
  html.document.body?.append(input);
  try {
    final changed = input.onChange.first;
    // Chrome fires cancel on the input; window focus is the fallback for
    // browsers that do not.
    final cancelled = Future.any<Object?>([
      input.on['cancel'].first,
      html.window.onFocus.first.then((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 350));
        return null;
      }),
    ]);
    input.click();
    final winner = await Future.any<Object?>([
      changed.then((_) => 'changed'),
      cancelled.then((_) => 'cancelled'),
    ]);
    if (winner != 'changed') return const [];
    final files = input.files ?? const <html.File>[];
    final result = <PickedWebFile>[];
    for (final file in files) {
      final reader = html.FileReader()..readAsArrayBuffer(file);
      await reader.onLoad.first;
      result.add(
        PickedWebFile(
          name: file.name,
          bytes: Uint8List.view(reader.result as ByteBuffer),
        ),
      );
    }
    return result;
  } finally {
    input.remove();
  }
}
