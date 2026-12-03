import '../ports/boleta_delivery_port.dart';

class RecordingBoletaDeliveryPort implements BoletaDeliveryPort {
  final deliveries = <BoletaDeliveryRequest>[];

  @override
  Future<void> deliver(BoletaDeliveryRequest request) async {
    deliveries.add(request);
  }
}