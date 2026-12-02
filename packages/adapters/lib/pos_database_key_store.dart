import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// Archivo de clave local (fuera del ZIP de backup; no versionar).
const kPosDatabaseKeyFileName = '.atria_db_key';

const _keyLengthBytes = 32;

/// Persiste clave aleatoria junto a la base (RNF-012, DEC-018).
class PosDatabaseKeyStore {
  const PosDatabaseKeyStore();

  /// Clave en hexadecimal para `PRAGMA hexkey` / `rekey`.
  String loadOrCreateHexSync(String databaseFilePath) {
    final keyFile = _keyFile(databaseFilePath);
    if (keyFile.existsSync()) {
      final bytes = keyFile.readAsBytesSync();
      if (bytes.length >= _keyLengthBytes) {
        return _bytesToHex(bytes.sublist(0, _keyLengthBytes));
      }
    }
    final fresh = _randomKeyBytes();
    keyFile.parent.createSync(recursive: true);
    keyFile.writeAsBytesSync(fresh, flush: true);
    return _bytesToHex(fresh);
  }

  File _keyFile(String databaseFilePath) {
    final dir = File(databaseFilePath).parent.path;
    return File(p.join(dir, kPosDatabaseKeyFileName));
  }

  static Uint8List _randomKeyBytes() {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(_keyLengthBytes, (_) => random.nextInt(256)),
    );
  }

  static String _bytesToHex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}