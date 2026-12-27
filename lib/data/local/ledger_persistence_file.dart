import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import 'ledger_persistence_contract.dart';

class FileLedgerPersistence implements LedgerPersistence {
  FileLedgerPersistence({
    Future<Directory> Function()? documentsDirectoryProvider,
  }) : _documentsDirectoryProvider =
            documentsDirectoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _documentsDirectoryProvider;

  @override
  Future<String?> read() async {
    final file = await _dataFile();
    if (!await file.exists()) return null;
    return file.readAsString();
  }

  @override
  Future<void> write(String json) async {
    final file = await _dataFile();
    await file.parent.create(recursive: true);
    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(json, flush: true);
    await temporaryFile.rename(file.path);
  }

  Future<File> _dataFile() async {
    final directory = await _documentsDirectoryProvider();
    return File('${directory.path}${Platform.pathSeparator}'
        '${AppConstants.localDataFileName}');
  }
}

LedgerPersistence createLedgerPersistence() => FileLedgerPersistence();
