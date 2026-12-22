import 'dart:typed_data';

/// A file selected through the browser's native file input.
class PickedWebFile {
  const PickedWebFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Opens the browser file picker, or returns null on platforms without one.
///
/// An empty list means the user cancelled.
Future<List<PickedWebFile>?> pickWebFiles({
  required bool imagesOnly,
  bool multiple = false,
  String? accept,
}) async => null;
