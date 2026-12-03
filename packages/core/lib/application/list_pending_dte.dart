import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/dte_queue_repository.dart';
import 'ports/session_provider.dart';

class ListPendingDte {
  ListPendingDte(this._queue, [this._sessions]);

  final DteQueueRepository _queue;
  final SessionProvider? _sessions;

  Future<List<DteQueueEntry>> call(StoreId storeId) async {
    if (_sessions != null) {
      AuthPolicy.require(
        requireActiveSession(_sessions!),
        Permission.consultarCertificado,
      );
    }
    return _queue.listPending(storeId);
  }
}