import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// A picked file ready for a presigned upload.
class PickedArtifact {
  const PickedArtifact({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

Future<List<PickedArtifact>> pickArtifactFiles() async {
  final result = await FilePicker.platform.pickFiles(
    allowMultiple: true,
    withData: true,
  );
  if (result == null) return const [];
  return [
    for (final file in result.files)
      if (file.bytes != null)
        PickedArtifact(name: file.name, bytes: file.bytes!),
  ];
}
