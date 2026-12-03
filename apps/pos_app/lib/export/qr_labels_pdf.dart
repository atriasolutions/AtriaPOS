import 'dart:typed_data';

import 'package:core/api/api.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// DEC-051 / DEC-080: A4, grilla 3×5.
const _cols = 3;
const _rows = 5;
const _labelsPerPage = _cols * _rows;

bool productHasLabelData(ProductResponse product) {
  final qr = product.qrPayload?.trim();
  final barcode = product.barcode?.trim();
  return (qr != null && qr.isNotEmpty) ||
      (barcode != null && barcode.isNotEmpty);
}

Future<Uint8List> buildQrLabelsPdfBytes(List<ProductResponse> products) async {
  final printable = products.where(productHasLabelData).toList();
  final pdf = pw.Document();
  var pagesAdded = 0;
  for (var i = 0; i < printable.length; i += _labelsPerPage) {
    final chunk = printable.sublist(
      i,
      i + _labelsPerPage > printable.length
          ? printable.length
          : i + _labelsPerPage,
    );
    final tiles = <pw.Widget>[];
    for (final product in chunk) {
      tiles.add(_labelTile(product));
    }
    if (tiles.isEmpty) continue;
    while (tiles.length < _labelsPerPage) {
      tiles.add(pw.SizedBox());
    }
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (ctx) => pw.GridView(
          crossAxisCount: _cols,
          childAspectRatio: 1.15,
          children: tiles,
        ),
      ),
    );
    pagesAdded++;
  }

  if (pagesAdded == 0) {
    pdf.addPage(
      pw.Page(
        build: (ctx) => pw.Center(child: pw.Text('Sin etiquetas exportables')),
      ),
    );
  }
  return pdf.save();
}

pw.Widget _labelTile(ProductResponse product) {
  final name = product.name.length > 28
      ? '${product.name.substring(0, 25)}...'
      : product.name;
  final barcode = product.barcode?.trim();
  final payload = product.qrPayload?.trim();
  final codeChildren = <pw.Widget>[
    pw.Text(name, style: pw.TextStyle(fontSize: 9)),
    pw.SizedBox(height: 4),
  ];

  if (barcode != null && barcode.isNotEmpty) {
    final spec = _barcodeSpec(barcode);
    codeChildren.addAll([
      pw.BarcodeWidget(
        barcode: spec.barcode,
        data: spec.data,
        width: 120,
        height: 36,
        drawText: true,
      ),
      pw.SizedBox(height: 2),
    ]);
  }

  if (payload != null && payload.isNotEmpty) {
    final qrSize = barcode != null && barcode.isNotEmpty ? 48.0 : 72.0;
    codeChildren.addAll([
      pw.BarcodeWidget(
        barcode: pw.Barcode.qrCode(),
        data: payload,
        width: qrSize,
        height: qrSize,
      ),
      pw.SizedBox(height: 2),
      pw.Text(
        _shortPayload(payload),
        style: const pw.TextStyle(fontSize: 6),
      ),
    ]);
  }

  return pw.Container(
    padding: const pw.EdgeInsets.all(6),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(width: 0.5),
    ),
    child: pw.Column(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: codeChildren,
    ),
  );
}

({pw.Barcode barcode, String data}) _barcodeSpec(String raw) {
  final trimmed = raw.trim();
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length == 13 && _isValidEan13(digits)) {
    return (barcode: pw.Barcode.ean13(), data: digits);
  }
  if (digits.length == 8 && _isValidEan8(digits)) {
    return (barcode: pw.Barcode.ean8(), data: digits);
  }
  return (barcode: pw.Barcode.code128(), data: trimmed);
}

bool _isValidEan13(String digits) {
  if (!RegExp(r'^\d{13}$').hasMatch(digits)) return false;
  final check = _eanCheckDigit(digits.substring(0, 12));
  return check == int.parse(digits[12]);
}

bool _isValidEan8(String digits) {
  if (!RegExp(r'^\d{8}$').hasMatch(digits)) return false;
  final check = _eanCheckDigit(digits.substring(0, 7));
  return check == int.parse(digits[7]);
}

int _eanCheckDigit(String withoutCheck) {
  var sum = 0;
  for (var i = 0; i < withoutCheck.length; i++) {
    final d = int.parse(withoutCheck[i]);
    sum += d * (i.isEven ? 1 : 3);
  }
  return (10 - (sum % 10)) % 10;
}

Future<void> exportQrLabelsPdf(
  BuildContext context,
  List<ProductResponse> products,
) async {
  final printable = products.where(productHasLabelData).toList();
  if (printable.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Los productos seleccionados no tienen QR ni código de barras.',
          ),
        ),
      );
    }
    return;
  }
  final bytes = await buildQrLabelsPdfBytes(printable);
  if (!context.mounted) return;
  final location = await getSaveLocation(
    suggestedName: 'etiquetas_catalogo.pdf',
    acceptedTypeGroups: const [
      XTypeGroup(
        label: 'PDF',
        extensions: ['pdf'],
        mimeTypes: ['application/pdf'],
      ),
    ],
  );
  if (location == null) return;
  final xFile = XFile.fromData(
    bytes,
    mimeType: 'application/pdf',
    name: 'etiquetas_catalogo.pdf',
  );
  await xFile.saveTo(location.path);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF guardado.')),
    );
  }
}

String _shortPayload(String payload) {
  if (payload.length <= 24) return payload;
  return '${payload.substring(0, 21)}...';
}