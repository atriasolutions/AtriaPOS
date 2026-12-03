import '../ports/sale_emitted_complement_port.dart';

class RecordingSaleEmittedComplementPort implements SaleEmittedComplementPort {
  final events = <SaleEmittedComplementEvent>[];

  @override
  Future<void> onSaleEmitted(SaleEmittedComplementEvent event) async {
    events.add(event);
  }
}

class FailingSaleEmittedComplementPort implements SaleEmittedComplementPort {
  @override
  Future<void> onSaleEmitted(SaleEmittedComplementEvent event) async {
    throw StateError('complement unavailable');
  }
}