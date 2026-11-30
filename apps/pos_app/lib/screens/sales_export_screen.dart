import 'dart:convert';

import 'package:core/api/api.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';
import '../util/api_failure_handler.dart';
import '../util/sales_export_file.dart';

class SalesExportScreen extends StatefulWidget {
  const SalesExportScreen({super.key, required this.composition});

  final PosComposition composition;

  @override
  State<SalesExportScreen> createState() => _SalesExportScreenState();
}

class _SalesExportScreenState extends State<SalesExportScreen> {
  late DateTime _fromLocal;
  late DateTime _toLocal;
  bool _includeInvoiceRut = false;
  bool _exporting = false;
  int? _lastRowCount;
  String? _lastSavedPath;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _fromLocal = DateTime(now.year, now.month, now.day);
    _toLocal = DateTime(now.year, now.month, now.day);
  }

  static String _ymd(DateTime localMidnight) {
    final y = localMidnight.year.toString().padLeft(4, '0');
    final m = localMidnight.month.toString().padLeft(2, '0');
    final d = localMidnight.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = isFrom ? _fromLocal : _toLocal;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      final local = DateTime(picked.year, picked.month, picked.day);
      if (isFrom) {
        _fromLocal = local;
      } else {
        _toLocal = local;
      }
    });
  }

  Future<void> _export() async {
    try {
      if (_toLocal.isBefore(_fromLocal)) {
        _snack('La fecha hasta no puede ser anterior a desde.');
        return;
      }
      setState(() => _exporting = true);
      final result = await widget.composition.reportService.exportSales(
        widget.composition.requireStoreId,
        SalesExportRequest(
          fromDate: _ymd(_fromLocal),
          toDate: _ymd(_toLocal),
          includeInvoiceRut: _includeInvoiceRut,
        ),
      );
      if (!mounted) return;
      setState(() => _exporting = false);
      switch (result) {
      case ApiSuccess<SalesExportResponse>(data: final data):
        try {
          final bytes = base64Decode(data.csvBase64);
          final path = await saveSalesExportCsv(data.fileName, bytes);
          if (!mounted) return;
          setState(() {
            _lastRowCount = data.rowCount;
            _lastSavedPath = path;
          });
          _snack(
            'Exportadas ${data.rowCount} ventas. Guardado en:\n$path',
            key: const Key('sales_export_saved_snackbar'),
          );
        } on Object catch (e) {
          if (!mounted) return;
          _snack(
            'No se pudo guardar el archivo: $e',
            key: const Key('sales_export_save_error'),
          );
        }
      case ApiFailure<SalesExportResponse>(error: final e):
        if (handleApiFailure(context, widget.composition, e)) return;
        _snack(
          e.message,
          key: const Key('sales_export_api_failure'),
        );
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _exporting = false);
      _snack(
        'Error inesperado: $e',
        key: const Key('sales_export_uncaught'),
      );
    }
  }

  void _snack(String message, {Key? key}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: key,
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exportar ventas (CSV)')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Rango máximo 31 días. Archivo UTF-8 para el contador.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Desde'),
            subtitle: Text(
              _ymd(_fromLocal),
              key: const Key('sales_export_from_label'),
            ),
            trailing: IconButton(
              key: const Key('sales_export_pick_from'),
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _pickDate(isFrom: true),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hasta'),
            subtitle: Text(
              _ymd(_toLocal),
              key: const Key('sales_export_to_label'),
            ),
            trailing: IconButton(
              key: const Key('sales_export_pick_to'),
              icon: const Icon(Icons.calendar_today),
              onPressed: () => _pickDate(isFrom: false),
            ),
          ),
          SwitchListTile(
            key: const Key('sales_export_include_rut'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Incluir RUT receptor (facturas)'),
            value: _includeInvoiceRut,
            onChanged: (v) => setState(() => _includeInvoiceRut = v),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('sales_export_submit'),
            onPressed: _exporting ? null : _export,
            icon: _exporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.file_download_outlined),
            label: const Text('Generar y guardar CSV'),
          ),
          if (_lastRowCount != null) ...[
            const SizedBox(height: 24),
            Text(
              'Última exportación: $_lastRowCount ventas',
              key: const Key('sales_export_row_count'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (_lastSavedPath != null)
              Text(
                _lastSavedPath!,
                key: const Key('sales_export_saved_path'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ],
      ),
    );
  }
}