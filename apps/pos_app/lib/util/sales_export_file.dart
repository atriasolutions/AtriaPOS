import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Guarda CSV de ventas en carpeta `exports` del directorio de documentos (Windows/desktop).
Future<String> saveSalesExportCsv(String fileName, List<int> bytes) async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return _saveToDirectory(_testExportsDirectory(), fileName, bytes);
  }
  final exports = await _exportsDirectory();
  return _saveToDirectory(exports, fileName, bytes);
}

String _saveToDirectory(Directory exports, String fileName, List<int> bytes) {
  final file = File('${exports.path}${Platform.pathSeparator}$fileName');
  file.writeAsBytesSync(bytes, flush: true);
  return file.path;
}

Future<Directory> _exportsDirectory() async {
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return _testExportsDirectory();
  }
  try {
    final base = await getApplicationDocumentsDirectory()
        .timeout(const Duration(seconds: 2));
    final exports = Directory(
      '${base.path}${Platform.pathSeparator}exports',
    );
    if (!exports.existsSync()) {
      exports.createSync(recursive: true);
    }
    return exports;
  }   on Object {
    return _testExportsDirectory();
  }
}

Directory _testExportsDirectory() {
  final fallback = Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}atria_pos_exports',
  );
  if (!fallback.existsSync()) {
    fallback.createSync(recursive: true);
  }
  return fallback;
}