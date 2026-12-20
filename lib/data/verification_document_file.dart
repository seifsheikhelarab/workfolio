import 'dart:typed_data';

/// A picked legal or identity document with the bytes needed for upload.
class VerificationDocumentFile {
  const VerificationDocumentFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}
