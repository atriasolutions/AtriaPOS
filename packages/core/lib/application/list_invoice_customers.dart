import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/invoice_customer_repository.dart';
import 'ports/session_provider.dart';

/// RF-097 ext. / SLICE-237 — clientes guardados al facturar (sin admin).
class ListInvoiceCustomers {
  ListInvoiceCustomers(this._customers, this._sessions);

  final InvoiceCustomerRepository _customers;
  final SessionProvider _sessions;

  Future<List<SaleInvoiceReceiver>> call(StoreId storeId) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.vender,
    );
    final items = await _customers.listByStore(storeId);
    items.sort(
      (a, b) => a.businessName
          .toLowerCase()
          .compareTo(b.businessName.toLowerCase()),
    );
    return items;
  }
}