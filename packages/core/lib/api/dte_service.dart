import '../application/application.dart';
import '../domain/domain.dart';
import 'api_error.dart';
import 'api_result.dart';
import 'dte_dtos.dart';

class DteService {
  factory DteService({
    DteQueueRepository? queueRepository,
    SaleRepository? saleRepository,
    CreditNoteRepository? creditNoteRepository,
    DteGateway? dteGateway,
    SessionProvider? sessionProvider,
    SaleEmittedComplementPort? saleEmittedComplementPort,
  }) {
    final queue = queueRepository ?? InMemoryDteQueueRepository();
    final sales = saleRepository ?? InMemorySaleRepository();
    final creditNotes =
        creditNoteRepository ?? InMemoryCreditNoteRepository();
    final dte = dteGateway ?? FakeDteGateway();
    final sessions = sessionProvider ?? InMemorySessionProvider.supervisor();
    return DteService._(
      queue,
      sales,
      creditNotes,
      dte,
      sessions,
      saleEmittedComplementPort,
    );
  }

  DteService._(
    DteQueueRepository queue,
    SaleRepository sales,
    CreditNoteRepository creditNotes,
    DteGateway dte,
    SessionProvider sessions,
    SaleEmittedComplementPort? saleEmittedComplementPort,
  )   : _listPending = ListPendingDte(queue, sessions),
        _retry = RetryPendingDte(
          queue,
          sales,
          creditNotes,
          dte,
          sessions,
          saleEmittedComplementPort,
        );

  final ListPendingDte _listPending;
  final RetryPendingDte _retry;

  Future<ApiResult<DteQueueListResponse>> listQueue(StoreId storeId) async {
    try {
      final entries = await _listPending(storeId);
      return ApiSuccess(
        DteQueueListResponse(
          items: entries
              .map(
                (e) => DteQueueEntryResponse(
                  saleId: e.saleId,
                  documentType: e.documentType,
                  documentId: e.documentId,
                  attempts: e.attempts,
                  lastError: e.lastError,
                  createdAt: e.createdAt.toUtc().toIso8601String(),
                ),
              )
              .toList(),
        ),
        statusCode: 200,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<DteRetryResponse>> retryQueue(StoreId storeId) async {
    try {
      final result = await _retry(storeId);
      return ApiSuccess(
        DteRetryResponse(
          processed: result.processed,
          failed: result.failed,
        ),
        statusCode: 200,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }
}