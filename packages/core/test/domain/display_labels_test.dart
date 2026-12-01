import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('PaymentMethod displayLabelForApi', () {
    expect(PaymentMethod.displayLabelForApi('EFECTIVO'), 'Efectivo');
    expect(PaymentMethod.displayLabelForApi('DEBITO'), 'Débito');
  });

  test('DteStatus displayLabelForApi', () {
    expect(DteStatus.displayLabelForApi('EMITIDA'), 'Emitida');
    expect(
      DteStatus.displayLabelForApi('PENDIENTE_DTE'),
      'Pendiente de envío al SII',
    );
  });

  test('SaleStatus displayLabelForApi', () {
    expect(SaleStatus.displayLabelForApi('CONFIRMADA'), 'Confirmada');
    expect(SaleStatus.displayLabelForApi('ANULADA'), 'Anulada');
  });
}