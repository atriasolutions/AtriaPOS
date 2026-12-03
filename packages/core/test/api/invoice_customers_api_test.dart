import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

import '../support/invoice_receiver_fixture.dart';

void main() {
  const storeId = 't1';

  test('SC-237-API-01 listInvoiceCustomers', () async {
    final customers = InMemoryInvoiceCustomerRepository();
    await customers.save(storeId, sampleSaleInvoiceReceiver());
    final service = SaleService(
      sessionProvider: InMemorySessionProvider.cajero(),
      invoiceCustomerRepository: customers,
    );
    final result = await service.listInvoiceCustomers(storeId);
    expect(result, isA<ApiSuccess<ListInvoiceCustomersResponse>>());
    final data = (result as ApiSuccess<ListInvoiceCustomersResponse>).data;
    expect(data.items.single.businessName, 'Cliente SpA');
    expect(data.items.single.rut, '12.345.678-5');
  });
}