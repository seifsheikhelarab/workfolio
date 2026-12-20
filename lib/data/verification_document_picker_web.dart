// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:typed_data';

import 'verification_document_file.dart';

Future<List<VerificationDocumentFile>> pickVerificationDocumentFiles() async {
  final input = html.FileUploadInputElement()
    ..multiple = true
    ..accept = '.pdf,.png,.jpg,.jpeg';
  input.click();
  await input.onChange.first;
  final files = input.files ?? const [];
  final result = <VerificationDocumentFile>[];
  for (final file in files) {
    final reader = html.FileReader()..readAsArrayBuffer(file);
    await reader.onLoad.first;
    final buffer = reader.result as ByteBuffer;
    result.add(
      VerificationDocumentFile(
        name: file.name,
        bytes: Uint8List.view(buffer),
      ),
    );
  }
  return result;
}
