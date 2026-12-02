import 'dart:io';

import 'package:adapters/adapters.dart';
import 'package:adapters/src/pos_database_cipher.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final cipherAvailable = posDatabaseEncryptionAvailable();

  test(
    'SC-213-01 base cifrada no tiene cabecera SQLite en claro',
    () async {
      final dir = await Directory.systemTemp.createTemp('atria_cipher_test');
      final dbPath = p.join(dir.path, 'encrypted.sqlite');
      final db = openPosDatabaseFile(dbPath);
      try {
        await db.customStatement('SELECT 1');
      } finally {
        await closePosDatabase(db);
      }
      expect(isPlaintextSqliteFile(File(dbPath)), isFalse);
      expect(File(p.join(dir.path, kPosDatabaseKeyFileName)).existsSync(), isTrue);
    },
    skip: cipherAvailable ? false : 'sqlite3mc no disponible en este runtime',
  );

  test(
    'SC-213-02 migra SQLite legado sin cifrar',
    () async {
      final dir = await Directory.systemTemp.createTemp('atria_cipher_migrate');
      final dbPath = p.join(dir.path, 'migrate.sqlite');
      final plain = openPosDatabaseFile(dbPath, enableEncryption: false);
      try {
        await plain.customStatement(
          'CREATE TABLE IF NOT EXISTS probe (id INTEGER PRIMARY KEY)',
        );
        await plain.customStatement('INSERT INTO probe (id) VALUES (1)');
      } finally {
        await closePosDatabase(plain);
      }
      final dbFile = File(dbPath);
      expect(isPlaintextSqliteFile(dbFile), isTrue);
      final header = dbFile.readAsBytesSync().sublist(0, 15);
      expect(String.fromCharCodes(header), 'SQLite format 3');

      final encrypted = openPosDatabaseFile(dbPath);
      try {
        final rows = await encrypted
            .customSelect('SELECT id FROM probe')
            .get();
        expect(rows, hasLength(1));
      } finally {
        await closePosDatabase(encrypted);
      }
      expect(isPlaintextSqliteFile(File(dbPath)), isFalse);

      final reopen = openPosDatabaseFile(dbPath);
      try {
        final rows = await reopen.customSelect('SELECT id FROM probe').get();
        expect(rows.single.data['id'], 1);
      } finally {
        await closePosDatabase(reopen);
      }
    },
    skip: cipherAvailable ? false : 'sqlite3mc no disponible en este runtime',
  );
}