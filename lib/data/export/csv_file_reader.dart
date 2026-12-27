import 'csv_file_reader_stub.dart'
    if (dart.library.io) 'csv_file_reader_io.dart'
    if (dart.library.js_interop) 'csv_file_reader_web.dart' as platform;
import 'package:file_picker/file_picker.dart';

Future<List<int>?> readPickedCsv(PlatformFile file) =>
    platform.readPickedCsv(file);
