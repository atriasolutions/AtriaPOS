import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/boleta_delivery_port.dart';
import 'ports/sale_repository.dart';
import 'ports/session_provider.dart';

class SendSaleBoletaInput {
  const SendSaleBoletaInput({
    required this.storeId,
    required this.saleId,
    required this.channel,
    required this.destination,
  });

  final StoreId storeId;
  final SaleId saleId;
  final BoletaDeliveryChannel channel;
  final String destination;
}

class SendSaleBoletaResult {
  const SendSaleBoletaResult({
    required this.channel,
    required this.destination,
  });

  final BoletaDeliveryChannel channel;
  final String destination;
}

class SendSaleBoleta {
  SendSaleBoleta(
    this._sales,
    this._delivery,
    this._sessions,
  );

  final SaleRepository _sales;
  final BoletaDeliveryPort _delivery;
  final SessionProvider _sessions;

  Future<SendSaleBoletaResult> call(SendSaleBoletaInput input) async {
    AuthPolicy.require(requireActiveSession(_sessions), Permission.vender);
    final dest = input.destination.trim();
    if (dest.isEmpty) {
      throw const ValidationFailure('Indique destino de envío');
    }
    switch (input.channel) {
      case BoletaDeliveryChannel.correo:
        if (!dest.contains('@')) {
          throw const ValidationFailure('Correo inválido');
        }
      case BoletaDeliveryChannel.whatsapp:
        final digits = dest.replaceAll(RegExp(r'\D'), '');
        if (digits.length < 9) {
          throw const ValidationFailure('Teléfono WhatsApp inválido');
        }
    }

    final sale = await _sales.findById(input.storeId, input.saleId);
    if (sale == null) {
      throw const ValidationFailure('Venta no encontrada');
    }
    if (sale.dteStatus != DteStatus.emitida) {
      throw const ValidationFailure(
        'Solo se envía boleta con DTE emitido',
      );
    }

    await _delivery.deliver(
      BoletaDeliveryRequest(
        storeId: input.storeId,
        saleId: input.saleId,
        channel: input.channel,
        destination: dest,
        folio: sale.folio,
        pdfUrl: sale.pdfUrl,
      ),
    );

    return SendSaleBoletaResult(
      channel: input.channel,
      destination: dest,
    );
  }
}