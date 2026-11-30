import 'dart:convert';

import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/sale_repository.dart';
import 'ports/session_provider.dart';

class ExportSalesCsvInput {
  const ExportSalesCsvInput({
    required this.storeId,
    required this.fromLocal,
    required this.toLocalInclusive,
    this.includeInvoiceRut = false,
  });

  final StoreId storeId;
  final DateTime fromLocal;
  final DateTime toLocalInclusive;
  final bool includeInvoiceRut;
}

class ExportSalesCsvResult {
  const ExportSalesCsvResult({
    required this.fileName,
    required this.csvBytes,
    required this.rowCount,
  });

  final String fileName;
  final List<int> csvBytes;
  final int rowCount;

  String get csvBase64 => base64Encode(csvBytes);
}

class ExportSalesCsv {
  ExportSalesCsv(this._sales, this._sessions);

  final SaleRepository _sales;
  final SessionProvider _sessions;

  Future<ExportSalesCsvResult> call(ExportSalesCsvInput input) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.consultarReportes,
    );

    final from = DateTime(
      input.fromLocal.year,
      input.fromLocal.month,
      input.fromLocal.day,
    );
    final toInclusive = DateTime(
      input.toLocalInclusive.year,
      input.toLocalInclusive.month,
      input.toLocalInclusive.day,
    );
    AuditDateRangePolicy.validateInclusiveRange(from, toInclusive);

    final fromUtc = AuditDateRangePolicy.fromInclusiveUtc(from);
    final toExclusive = AuditDateRangePolicy.toExclusiveUtc(toInclusive);

    final sales = await _sales.listByStoreCreatedBetween(
      input.storeId,
      fromUtc,
      toExclusive,
    );

    final bytes = SalesExportCsv.toUtf8Bytes(
      sales,
      includeInvoiceRut: input.includeInvoiceRut,
    );

    final fromLabel = _fileDate(from);
    final toLabel = _fileDate(toInclusive);
    return ExportSalesCsvResult(
      fileName: 'ventas_${fromLabel}_$toLabel.csv',
      csvBytes: bytes,
      rowCount: sales.length,
    );
  }

  static String _fileDate(DateTime local) {
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}