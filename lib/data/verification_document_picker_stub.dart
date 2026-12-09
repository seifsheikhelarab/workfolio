import 'package:image_picker/image_picker.dart';

Future<List<String>> pickVerificationDocuments() async {
  final images = await ImagePicker().pickMultiImage(imageQuality: 80);
  return images.map((image) => image.name).toList();
}
