import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-184-01 fake aprueba y devuelve voucher', () async {
    final gateway = FakePaymentTerminalGateway();
    final result = await gateway.charge(
      const PaymentTerminalChargeRequest(
        storeId: storeId,
        saleDraftId: 'cart_1',
        amountClp: 9900,
        paymentMethodHint: PaymentMethod.debito,
      ),
    );
    expect(result.isApproved, isTrue);
    expect(result.voucherRef, isNotNull);
    expect(result.authorizedAmountClp, 9900);
    expect(result.cardBrand, 'VISA');
  });

  test('SC-184-01b idempotencia mismo saleDraftId', () async {
    final gateway = FakePaymentTerminalGateway();
    const req = PaymentTerminalChargeRequest(
      storeId: storeId,
      saleDraftId: 'cart_dup',
      amountClp: 1000,
    );
    final first = await gateway.charge(req);
    final second = await gateway.charge(req);
    expect(second.voucherRef, first.voucherRef);
  });

  test('SC-184-02 fake rechazado', () async {
    final gateway = FakePaymentTerminalGateway(
      mode: FakePaymentTerminalMode.reject,
    );
    final result = await gateway.charge(
      const PaymentTerminalChargeRequest(
        storeId: storeId,
        saleDraftId: 'cart_x',
        amountClp: 500,
      ),
    );
    expect(result.isApproved, isFalse);
    expect(result.status, PaymentTerminalChargeStatus.rechazado);
  });
}