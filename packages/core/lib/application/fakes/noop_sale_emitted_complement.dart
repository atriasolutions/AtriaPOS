import '../ports/sale_emitted_complement_port.dart';

class NoOpSaleEmittedComplementPort implements SaleEmittedComplementPort {
  const NoOpSaleEmittedComplementPort();

  @override
  Future<void> onSaleEmitted(SaleEmittedComplementEvent event) async {}
}