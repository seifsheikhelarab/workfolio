import 'package:image_picker/image_picker.dart';

import 'verification_document_file.dart';

Future<List<VerificationDocumentFile>> pickVerificationDocumentFiles() async {
  final images = await ImagePicker().pickMultiImage(imageQuality: 80);
  return [
    for (final image in images)
      VerificationDocumentFile(
        name: image.name,
        bytes: await image.readAsBytes(),
      ),
  ];
}
