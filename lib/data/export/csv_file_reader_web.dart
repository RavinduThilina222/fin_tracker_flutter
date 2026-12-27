import 'package:file_picker/file_picker.dart';

Future<List<int>?> readPickedCsv(PlatformFile file) async => file.bytes;
