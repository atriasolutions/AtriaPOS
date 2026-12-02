import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/backup/pos_data_backup.dart';

void main() {
  test('SC-207-01 export y SC-208-01 restore conservan hash', () async {
    final dir = await Directory.systemTemp.createTemp('atria_backup_test');
    final dbPath = '${dir.path}${Platform.pathSeparator}pos.sqlite';
    final zipPath = '${dir.path}${Platform.pathSeparator}backup.zip';
    final restoredPath = '${dir.path}${Platform.pathSeparator}restored.sqlite';
    await File(dbPath).writeAsBytes([1, 2, 3, 4, 5]);

    final manifest = await exportPosDataBackup(
      databaseFilePath: dbPath,
      outputZipPath: zipPath,
    );
    expect(File(zipPath).existsSync(), isTrue);
    expect(manifest.sha256, isNotEmpty);

    final restored = await restorePosDataBackup(
      backupZipPath: zipPath,
      targetDatabaseFilePath: restoredPath,
    );
    expect(restored.sha256, manifest.sha256);
    expect(await File(restoredPath).readAsBytes(), [1, 2, 3, 4, 5]);
  });

  test('SC-213-03 manifest v2 marca base cifrada en export', () async {
    final dir = await Directory.systemTemp.createTemp('atria_backup_cipher');
    final dbPath = '${dir.path}${Platform.pathSeparator}pos.sqlite';
    final zipPath = '${dir.path}${Platform.pathSeparator}cipher.zip';
    await File(dbPath).writeAsBytes([9, 8, 7]);

    final manifest = await exportPosDataBackup(
      databaseFilePath: dbPath,
      outputZipPath: zipPath,
      databaseEncrypted: true,
    );
    expect(manifest.version, 2);
    expect(manifest.databaseEncrypted, isTrue);

    final restored = await restorePosDataBackup(
      backupZipPath: zipPath,
      targetDatabaseFilePath:
          '${dir.path}${Platform.pathSeparator}restored.sqlite',
    );
    expect(restored.databaseEncrypted, isTrue);
  });
}