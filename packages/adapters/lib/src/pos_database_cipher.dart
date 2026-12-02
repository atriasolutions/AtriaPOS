import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

bool _isNotADatabaseError(Object error) {
  if (error is! SqliteException) return false;
  return error.resultCode == 26 || error.extendedResultCode == 26;
}

const sqlitePlaintextHeader = 'SQLite format 3';

/// Indica si el binario SQLite enlazado soporta cifrado (sqlite3mc).
bool sqliteDatabaseHasCipher(Database database) {
  try {
    return database.select('PRAGMA cipher').isNotEmpty;
  } catch (_) {
    return false;
  }
}

/// Detecta archivo SQLite sin cifrar por cabecera estándar.
bool isPlaintextSqliteFile(File file) {
  if (!file.existsSync() || file.lengthSync() < 16) {
    return false;
  }
  final raf = file.openSync(mode: FileMode.read);
  try {
    final header = raf.readSync(16);
    if (header.length < 15) return false;
    final prefix = String.fromCharCodes(header.sublist(0, 15));
    return prefix == sqlitePlaintextHeader;
  } finally {
    raf.closeSync();
  }
}

/// Configura clave y migra texto plano → cifrado con [PRAGMA rekey] (DEC-018).
void configureEncryptedDatabase(
  Database raw, {
  required String keyHex,
  required bool plaintextExisting,
}) {
  if (!sqliteDatabaseHasCipher(raw)) {
    throw UnsupportedError(
      'La base local requiere SQLite con cifrado (sqlite3mc). '
      'Revise hooks en pubspec y reconstruya la app.',
    );
  }

  void verifyReadable() {
    raw.execute('SELECT count(*) FROM sqlite_master');
  }

  void rekeyPlaintext() {
    // Base legada sin cifrar: sqlite3mc requiere clave vacía antes de rekey.
    try {
      raw.execute("PRAGMA key = ''");
    } catch (_) {
      // Algunas compilaciones aceptan abrir texto plano sin esta pragma.
    }
    raw.execute("PRAGMA hexrekey = '$keyHex'");
    verifyReadable();
  }

  if (plaintextExisting) {
    rekeyPlaintext();
    return;
  }

  try {
    raw.execute("PRAGMA hexkey = '$keyHex'");
    verifyReadable();
  } on Object catch (e) {
    if (!_isNotADatabaseError(e)) rethrow;
    rekeyPlaintext();
  }
}