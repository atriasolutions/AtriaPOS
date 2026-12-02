import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

const posBackupDatabaseEntry = 'pos.sqlite';
const posBackupManifestEntry = 'manifest.json';

class PosDataBackupManifest {
  PosDataBackupManifest({
    required this.version,
    required this.createdAt,
    required this.databaseFileName,
    required this.sha256,
    this.databaseEncrypted = false,
  });

  final int version;
  final String createdAt;
  final String databaseFileName;
  final String sha256;

  /// `true` si el archivo SQLite exportado ya estaba cifrado (SLICE-213).
  final bool databaseEncrypted;

  Map<String, dynamic> toJson() => {
        'version': version,
        'createdAt': createdAt,
        'databaseFileName': databaseFileName,
        'sha256': sha256,
        if (databaseEncrypted) 'databaseEncrypted': true,
      };

  static PosDataBackupManifest fromJson(Map<String, dynamic> json) {
    return PosDataBackupManifest(
      version: json['version'] as int? ?? 1,
      createdAt: json['createdAt'] as String? ?? '',
      databaseFileName:
          json['databaseFileName'] as String? ?? posBackupDatabaseEntry,
      sha256: json['sha256'] as String? ?? '',
      databaseEncrypted: json['databaseEncrypted'] as bool? ?? false,
    );
  }
}

/// Exporta SQLite activo + manifest con hash SHA-256 (DEC-036).
Future<PosDataBackupManifest> exportPosDataBackup({
  required String databaseFilePath,
  required String outputZipPath,
  bool databaseEncrypted = false,
}) async {
  final dbFile = File(databaseFilePath);
  if (!dbFile.existsSync()) {
    throw StateError('No se encontró la base de datos en $databaseFilePath');
  }
  final bytes = await dbFile.readAsBytes();
  final hash = sha256.convert(bytes).toString();
  final manifest = PosDataBackupManifest(
    version: databaseEncrypted ? 2 : 1,
    createdAt: DateTime.now().toUtc().toIso8601String(),
    databaseFileName: posBackupDatabaseEntry,
    sha256: hash,
    databaseEncrypted: databaseEncrypted,
  );
  final manifestBytes = utf8.encode(jsonEncode(manifest.toJson()));

  final archive = Archive()
    ..addFile(
      ArchiveFile(posBackupDatabaseEntry, bytes.length, bytes),
    )
    ..addFile(
      ArchiveFile(
        posBackupManifestEntry,
        manifestBytes.length,
        manifestBytes,
      ),
    );
  final zipBytes = ZipEncoder().encode(archive)!;
  await File(outputZipPath).writeAsBytes(zipBytes, flush: true);
  return manifest;
}

/// Restaura SQLite desde ZIP validando manifest (operador debe reiniciar POS).
Future<PosDataBackupManifest> restorePosDataBackup({
  required String backupZipPath,
  required String targetDatabaseFilePath,
}) async {
  final archive = ZipDecoder().decodeBytes(
    await File(backupZipPath).readAsBytes(),
  );
  ArchiveFile? dbEntry;
  ArchiveFile? manifestEntry;
  for (final file in archive.files) {
    if (file.name == posBackupDatabaseEntry ||
        file.name.endsWith('/$posBackupDatabaseEntry')) {
      dbEntry = file;
    } else if (file.name == posBackupManifestEntry ||
        file.name.endsWith('/$posBackupManifestEntry')) {
      manifestEntry = file;
    }
  }
  if (dbEntry == null || manifestEntry == null) {
    throw FormatException('Backup inválido: falta base o manifest.');
  }
  final manifestJson =
      jsonDecode(utf8.decode(manifestEntry.content)) as Map<String, dynamic>;
  final manifest = PosDataBackupManifest.fromJson(manifestJson);
  final dbBytes = dbEntry.content;
  final hash = sha256.convert(dbBytes).toString();
  if (hash != manifest.sha256) {
    throw FormatException(
      'Hash del backup no coincide (esperado ${manifest.sha256}, hallado $hash).',
    );
  }
  final target = File(targetDatabaseFilePath);
  await target.parent.create(recursive: true);
  if (target.existsSync()) {
    final backupName =
        '${target.path}.pre-restore-${DateTime.now().millisecondsSinceEpoch}';
    await target.copy(backupName);
  }
  await target.writeAsBytes(dbBytes, flush: true);
  return manifest;
}