import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-188-01 auditoría CONFIG incluye preset aplicado', () async {
    final configEvents = InMemoryStoreConfigEventRepository();
    final now = DateTime.utc(2026, 11, 30, 15);
    await configEvents.append(
      StoreConfigEvent(
        id: 'cfg_1',
        storeId: storeId,
        actorUserId: 'u_dueno',
        occurredAt: now,
        summary: 'Preset retail_alimentos aplicado',
      ),
    );
    final audit = GetAuditTrail(
      InMemorySaleRepository(),
      InMemoryStockMovementRepository(),
      InMemoryProductRepository(),
      InMemoryUserRepository(),
      InMemorySessionProvider.supervisor(),
      configEvents,
    );
    final trail = await audit(
      storeId,
      fromLocal: DateTime(2026, 11, 30),
      toLocalInclusive: DateTime(2026, 11, 30),
      categories: {AuditCategory.configuracion},
    );
    expect(trail.items, hasLength(1));
    expect(trail.items.single.category, AuditCategory.configuracion);
    expect(trail.items.single.summary, contains('retail_alimentos'));
  });
}