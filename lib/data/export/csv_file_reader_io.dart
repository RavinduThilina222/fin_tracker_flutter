import 'dart:io';

import 'package:file_picker/file_picker.dart';

Future<List<int>?> readPickedCsv(PlatformFile file) async {
  if (file.bytes != null) return file.bytes;
  final path = file.path;
  if (path == null) return null;
  return File(path).readAsBytes();
}
