import 'verification_document_file.dart';
import 'web_file_picker.dart';

Future<List<VerificationDocumentFile>> pickVerificationDocumentFiles() async {
  final files = await pickWebFiles(
    imagesOnly: false,
    multiple: true,
    accept: '.pdf,.png,.jpg,.jpeg',
  );
  if (files == null) return const [];
  return [
    for (final file in files)
      VerificationDocumentFile(name: file.name, bytes: file.bytes),
  ];
}
