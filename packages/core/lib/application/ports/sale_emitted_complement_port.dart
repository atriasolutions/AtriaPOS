import '../../domain/domain.dart';

/// Evento publicado al núcleo cuando una venta queda con DTE emitido (complemento Kora).
class SaleEmittedComplementEvent {
  const SaleEmittedComplementEvent({
    required this.storeId,
    required this.saleId,
    required this.totalClp,
    required this.dteDocumentType,
    this.folio,
    this.emittedAt,
  });

  final StoreId storeId;
  final SaleId saleId;
  final int totalClp;
  final int dteDocumentType;
  final int? folio;
  final DateTime? emittedAt;

  factory SaleEmittedComplementEvent.fromSale(Sale sale) {
    return SaleEmittedComplementEvent(
      storeId: sale.storeId,
      saleId: sale.id,
      totalClp: sale.totalClp,
      dteDocumentType: sale.dteDocumentType,
      folio: sale.folio,
      emittedAt: sale.createdAt,
    );
  }
}

/// Puerto opcional (doc 14). Núcleo opera con [NoOpSaleEmittedComplementPort].
abstract class SaleEmittedComplementPort {
  Future<void> onSaleEmitted(SaleEmittedComplementEvent event);
}