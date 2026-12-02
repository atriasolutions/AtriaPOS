import 'dart:io';

import 'package:adapters/adapters.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../backup/pos_data_backup.dart';
import '../di/pos_composition.dart';

class PosDataBackupScreen extends StatefulWidget {
  const PosDataBackupScreen({super.key, required this.composition});

  final PosComposition composition;

  @override
  State<PosDataBackupScreen> createState() => _PosDataBackupScreenState();
}

class _PosDataBackupScreenState extends State<PosDataBackupScreen> {
  bool _busy = false;
  String? _lastExportPath;
  String? _lastExportAt;

  String? get _dbPath => widget.composition.databaseFilePath;

  Future<void> _exportBackup() async {
    final dbPath = _dbPath;
    if (dbPath == null) {
      _snack('Respaldo no disponible en modo memoria de prueba.');
      return;
    }
    final stamp = DateTime.now();
    final suggested = 'atria-pos-backup-${stamp.year}'
        '${stamp.month.toString().padLeft(2, '0')}'
        '${stamp.day.toString().padLeft(2, '0')}.zip';
    final location = await getSaveLocation(
      suggestedName: suggested,
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Archivo ZIP', extensions: ['zip']),
      ],
    );
    if (location == null) return;
    setState(() => _busy = true);
    try {
      final manifest = await exportPosDataBackup(
        databaseFilePath: dbPath,
        outputZipPath: location.path,
        databaseEncrypted: !isPlaintextSqliteFile(File(dbPath)),
      );
      if (!mounted) return;
      setState(() {
        _lastExportPath = location.path;
        _lastExportAt = manifest.createdAt;
      });
      _snack(
        'Respaldo guardado.\nHuella SHA-256: ${manifest.sha256}\n${location.path}',
        key: const Key('pos_backup_export_ok'),
      );
    } on Object catch (e) {
      if (!mounted) return;
      _snack('No se pudo exportar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final dbPath = _dbPath;
    if (dbPath == null) {
      _snack('Restauración no disponible en modo memoria de prueba.');
      return;
    }
    final files = await openFiles(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Archivo ZIP', extensions: ['zip']),
      ],
    );
    if (files.isEmpty) return;
    final zipPath = files.first.path;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => _RestoreConfirmDialog(zipPath: zipPath),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final manifest = await restorePosDataBackup(
        backupZipPath: zipPath,
        targetDatabaseFilePath: dbPath,
      );
      if (!mounted) return;
      _snack(
        'Datos restaurados (${manifest.createdAt}). '
        'Cierre y vuelva a abrir Atria POS.',
        key: const Key('pos_backup_restore_ok'),
      );
    } on Object catch (e) {
      if (!mounted) return;
      _snack('La restauración falló: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String message, {Key? key}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(key: key, content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dbPath = _dbPath;
    return Scaffold(
      key: const Key('pos_data_backup_screen'),
      appBar: AppBar(title: const Text('Respaldo de datos')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Exporta o restaura la base de datos del POS en este equipo. '
              'No incluye certificados .pfx (reinstálalos tras restaurar si aplica).',
            ),
            if (dbPath != null) ...[
              const SizedBox(height: 12),
              Text('Base activa: $dbPath', style: Theme.of(context).textTheme.bodySmall),
            ],
            if (_lastExportPath != null) ...[
              const SizedBox(height: 12),
              Text('Última exportación: $_lastExportPath ($_lastExportAt)'),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('pos_backup_export_button'),
              onPressed: _busy ? null : _exportBackup,
              child: const Text('Exportar respaldo (.zip)'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const Key('pos_backup_restore_button'),
              onPressed: _busy ? null : _restoreBackup,
              child: const Text('Restaurar desde archivo…'),
            ),
            if (_busy) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class _RestoreConfirmDialog extends StatefulWidget {
  const _RestoreConfirmDialog({required this.zipPath});

  final String zipPath;

  @override
  State<_RestoreConfirmDialog> createState() => _RestoreConfirmDialogState();
}

class _RestoreConfirmDialogState extends State<_RestoreConfirmDialog> {
  final _controller = TextEditingController();
  static const _phrase = 'RESTAURAR';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ok = _controller.text.trim() == _phrase;
    return AlertDialog(
      key: const Key('pos_backup_restore_confirm_dialog'),
      title: const Text('Confirmar restauración'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Archivo:\n${widget.zipPath}'),
          const SizedBox(height: 12),
          const Text(
            'Se reemplazará la base de datos local. Escriba RESTAURAR para continuar.',
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('pos_backup_restore_confirm_field'),
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Confirmación',
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('pos_backup_restore_confirm_button'),
          onPressed: ok ? () => Navigator.of(context).pop(true) : null,
          child: const Text('Restaurar'),
        ),
      ],
    );
  }
}