import '../ports/boleta_delivery_port.dart';

class NoOpBoletaDeliveryPort implements BoletaDeliveryPort {
  const NoOpBoletaDeliveryPort();

  @override
  Future<void> deliver(BoletaDeliveryRequest request) async {}
}