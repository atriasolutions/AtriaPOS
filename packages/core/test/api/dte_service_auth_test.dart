import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-243-API-01 cajero no lista ni reintenta cola DTE', () async {
    final queue = InMemoryDteQueueRepository();
    final sessions = InMemorySessionProvider.cajero();
    final service = DteService(
      queueRepository: queue,
      sessionProvider: sessions,
    );

    final list = await service.listQueue(storeId);
    expect(list, isA<ApiFailure<DteQueueListResponse>>());
    expect((list as ApiFailure).statusCode, 403);

    final retry = await service.retryQueue(storeId);
    expect(retry, isA<ApiFailure<DteRetryResponse>>());
    expect((retry as ApiFailure).statusCode, 403);
  });
}