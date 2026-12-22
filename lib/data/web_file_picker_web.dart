// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:convert';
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
    input.click();
    final winner = await Future.any<Object?>([
      input.onChange.first.then((_) => 'changed'),
      Future<String>.delayed(const Duration(minutes: 10), () => 'timeout'),
    ]);
    if (winner != 'changed') return const [];
    final files = input.files ?? const <html.File>[];
    final result = <PickedWebFile>[];
    for (final file in files) {
      final reader = html.FileReader()..readAsDataUrl(file);
      await reader.onLoad.first;
      final dataUrl = reader.result as String;
      result.add(
        PickedWebFile(
          name: file.name,
          bytes: base64Decode(dataUrl.split(',').last),
        ),
      );
    }
    return result;
  } finally {
    input.remove();
  }
}
