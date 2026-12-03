import '../../domain/domain.dart';

abstract class InvoiceCustomerRepository {
  Future<SaleInvoiceReceiver?> findByRut(StoreId storeId, String rut);

  Future<List<SaleInvoiceReceiver>> listByStore(StoreId storeId);

  Future<void> save(StoreId storeId, SaleInvoiceReceiver receiver);
}
