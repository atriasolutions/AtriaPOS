import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import '../support/invoice_receiver_fixture.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryInvoiceCustomerRepository repository;
  late InMemorySessionProvider sessions;
  late ListInvoiceCustomers listCustomers;

  setUp(() {
    repository = InMemoryInvoiceCustomerRepository();
    sessions = InMemorySessionProvider.supervisor();
    listCustomers = ListInvoiceCustomers(repository, sessions);
  });

  test('SC-237-01 lista ordenada por razón social', () async {
    await repository.save(storeId, sampleSaleInvoiceReceiver());
    await repository.save(
      storeId,
      SaleInvoiceReceiver.validate(
        rutRaw: '11.111.111-1',
        businessNameRaw: 'Zeta Ltda',
        giroRaw: 'Servicios',
        emailRaw: 'z@z.cl',
        addressRaw: 'Calle 1',
        cityRaw: 'Santiago',
        communeRaw: 'Providencia',
        phoneRaw: '900000000',
      ),
    );
    final items = await listCustomers(storeId);
    expect(items, hasLength(2));
    expect(items.first.businessName, 'Cliente SpA');
    expect(items.last.businessName, 'Zeta Ltda');
  });

  test('SC-237-02 aísla por tienda', () async {
    await repository.save(storeId, sampleSaleInvoiceReceiver());
    await repository.save('t2', sampleSaleInvoiceReceiver());
    expect(await listCustomers(storeId), hasLength(1));
  });

  test('SC-237-03 sin sesión', () async {
    listCustomers = ListInvoiceCustomers(repository, InMemorySessionProvider());
    expect(() => listCustomers(storeId), throwsA(isA<CredentialFailure>()));
  });
}