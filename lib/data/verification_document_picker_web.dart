// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

Future<List<String>> pickVerificationDocuments() async {
  final input = html.FileUploadInputElement()
    ..multiple = true
    ..accept = '.pdf,.png,.jpg,.jpeg';
  input.click();
  await input.onChange.first;
  return input.files?.map((file) => file.name).toList() ?? const [];
}
