import 'dart:convert';

import 'dte_document_type.dart';
import 'payment.dart';
import 'sale.dart';

/// RF-062 — filas y encoding CSV ventas.
class SalesExportCsv {
  const SalesExportCsv._();

  static const headerBase = [
    'fecha_local',
    'sale_id',
    'total_clp',
    'change_clp',
    'document_type',
    'dte_status',
    'folio',
    'status_venta',
    'payment_summary',
    'seller_code',
  ];

  static const rutColumn = 'rut_receptor';

  static String paymentSummary(List<Payment> payments) {
    if (payments.isEmpty) return '';
    return payments
        .map((p) => '${p.method.apiValue}:${p.amountClp}')
        .join(';');
  }

  static String documentTypeLabel(int dteDocumentType) {
    return switch (dteDocumentType) {
      DteDocumentType.factura => 'FACTURA',
      DteDocumentType.notaCredito => 'NOTA_CREDITO',
      _ => 'BOLETA',
    };
  }

  static String fechaLocalYmd(DateTime createdAtUtc) {
    final local = createdAtUtc.toUtc();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static List<String> rowForSale(Sale sale, {required bool includeRut}) {
    final cells = <String>[
      fechaLocalYmd(sale.createdAt),
      sale.id,
      '${sale.totalClp}',
      '${sale.changeClp}',
      documentTypeLabel(sale.dteDocumentType),
      sale.dteStatus.apiValue,
      sale.folio?.toString() ?? '',
      sale.status.apiValue,
      paymentSummary(sale.payments),
      sale.sellerCode ?? '',
    ];
    if (includeRut) {
      cells.add(sale.invoiceReceiver?.rut ?? '');
    }
    return cells;
  }

  /// UTF-8 con BOM para Excel.
  static List<int> toUtf8Bytes(
    List<Sale> sales, {
    required bool includeInvoiceRut,
  }) {
    final header = [
      ...headerBase,
      if (includeInvoiceRut) rutColumn,
    ];
    final buffer = StringBuffer();
    buffer.write(_escapeCsvRow(header));
    buffer.writeln();
    final sorted = [...sales]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final sale in sorted) {
      buffer.write(_escapeCsvRow(
        rowForSale(sale, includeRut: includeInvoiceRut),
      ));
      buffer.writeln();
    }
    final body = utf8.encode(buffer.toString());
    return [0xEF, 0xBB, 0xBF, ...body];
  }

  static String _escapeCsvRow(List<String> cells) {
    return cells.map(_escapeCsvCell).join(',');
  }

  static String _escapeCsvCell(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}