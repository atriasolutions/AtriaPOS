import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

import 'pos_database_key_store.dart';
import 'src/database.dart';
import 'src/pos_database_cipher.dart';

/// Abre [AppDatabase] sobre archivo SQLite (app productiva / integration_test).
///
/// Con [enableEncryption] (default `true`), usa sqlite3mc + clave local
/// ([PosDatabaseKeyStore]). Migra bases legadas sin cifrar en el primer acceso.
AppDatabase openPosDatabaseFile(
  String filePath, {
  bool enableEncryption = true,
  PosDatabaseKeyStore? keyStore,
}) {
  final file = File(filePath);
  file.parent.createSync(recursive: true);

  if (!enableEncryption) {
    return AppDatabase(NativeDatabase(file));
  }

  final store = keyStore ?? const PosDatabaseKeyStore();
  final keyHex = store.loadOrCreateHexSync(filePath);
  final plaintextExisting = isPlaintextSqliteFile(file);

  return AppDatabase(
    NativeDatabase(
      file,
      setup: (raw) {
        configureEncryptedDatabase(
          raw,
          keyHex: keyHex,
          plaintextExisting: plaintextExisting,
        );
      },
    ),
  );
}

/// Indica si el runtime actual puede abrir bases cifradas (tests / diagnóstico).
bool posDatabaseEncryptionAvailable() {
  final probe = sqlite3.sqlite3.openInMemory();
  try {
    return sqliteDatabaseHasCipher(probe);
  } finally {
    probe.dispose();
  }
}

/// Base en memoria (widget tests, demos). Sin cifrado en reposo.
AppDatabase openPosDatabaseMemory() => AppDatabase(NativeDatabase.memory());

/// Cierra conexiones nativas (llamar al cerrar la app o en tearDown de tests).
Future<void> closePosDatabase(AppDatabase db) async {
  final executor = db.executor;
  await db.close();
  if (executor is NativeDatabase) {
    executor.close();
  }
}