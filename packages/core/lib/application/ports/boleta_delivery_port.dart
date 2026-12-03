import '../../domain/domain.dart';

class BoletaDeliveryRequest {
  const BoletaDeliveryRequest({
    required this.storeId,
    required this.saleId,
    required this.channel,
    required this.destination,
    this.folio,
    this.pdfUrl,
  });

  final StoreId storeId;
  final SaleId saleId;
  final BoletaDeliveryChannel channel;
  final String destination;
  final int? folio;
  final String? pdfUrl;
}

/// Envío boleta RF-052 — stub en MVP; proveedor real fuera del núcleo (DEC-085).
abstract class BoletaDeliveryPort {
  Future<void> deliver(BoletaDeliveryRequest request);
}