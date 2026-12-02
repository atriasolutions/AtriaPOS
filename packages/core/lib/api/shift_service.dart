import '../application/application.dart';
import '../domain/domain.dart';
import 'api_error.dart';
import 'api_result.dart';
import 'shift_dtos.dart';

class ShiftService {
  factory ShiftService({
    ShiftRepository? shiftRepository,
    SaleRepository? saleRepository,
    ShiftCashMovementRepository? shiftCashMovementRepository,
    SessionProvider? sessionProvider,
    TrustedClock? clock,
    CartRepository? cartRepository,
  }) {
    final shifts = shiftRepository ?? InMemoryShiftRepository();
    final sales = saleRepository ?? InMemorySaleRepository();
    final cashMovements =
        shiftCashMovementRepository ?? InMemoryShiftCashMovementRepository();
    final sessions =
        sessionProvider ?? InMemorySessionProvider.supervisor();
    final trustedClock = clock ?? MutableTrustedClock();
    return ShiftService._(
      shifts,
      sales,
      cashMovements,
      sessions,
      trustedClock,
      cartRepository,
    );
  }

  ShiftService._(
    ShiftRepository shifts,
    SaleRepository sales,
    ShiftCashMovementRepository cashMovements,
    SessionProvider sessions,
    TrustedClock clock,
    CartRepository? carts,
  )   : _open = OpenShift(shifts, clock),
        _getOpen = GetOpenShift(shifts),
        _close = CloseShift(shifts, sales, cashMovements, sessions, clock, carts),
        _recordCashMovement = RecordShiftCashMovement(
          shifts,
          sales,
          cashMovements,
          sessions,
          clock,
        ),
        _listCashMovements = ListShiftCashMovements(
          shifts,
          cashMovements,
          sessions,
        );

  final OpenShift _open;
  final GetOpenShift _getOpen;
  final CloseShift _close;
  final RecordShiftCashMovement _recordCashMovement;
  final ListShiftCashMovements _listCashMovements;

  Future<ApiResult<OpenShiftResponse>> openShift(
    StoreId storeId,
    OpenShiftRequest request,
  ) async {
    try {
      final shift = await _open(storeId, request.openingCashClp);
      return ApiSuccess(
        OpenShiftResponse(
          shiftId: shift.id,
          openingCashClp: shift.openingCashClp,
          openedAt: shift.openedAt.toUtc().toIso8601String(),
        ),
        statusCode: 201,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on ConflictFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 409,
      );
    }
  }

  Future<ApiResult<OpenShiftStatusResponse>> getOpenShift(StoreId storeId) async {
    try {
      final shift = await _getOpen(storeId);
      return ApiSuccess(
        OpenShiftStatusResponse(
          shiftId: shift.id,
          openingCashClp: shift.openingCashClp,
          openedAt: shift.openedAt.toUtc().toIso8601String(),
        ),
        statusCode: 200,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 404,
      );
    }
  }

  Future<ApiResult<CloseShiftResponse>> closeShift(
    StoreId storeId,
    ShiftId shiftId,
    CloseShiftRequest request,
  ) async {
    try {
      final report = await _close(storeId, shiftId, request.countedCashClp);
      return ApiSuccess(
        CloseShiftResponse(
          expectedCashClp: report.expectedCashClp,
          countedCashClp: report.countedCashClp,
          differenceClp: report.differenceClp,
          salesTotalClp: report.salesTotalClp,
          paymentTotalsClp: {
            for (final e in report.paymentTotalsClp.entries)
              e.key.apiValue: e.value,
          },
          openedAt: report.openedAt.toUtc().toIso8601String(),
          closedAt: report.closedAt.toUtc().toIso8601String(),
        ),
        statusCode: 200,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ShiftCashMovementResponse>> recordCashMovement(
    StoreId storeId,
    ShiftId shiftId,
    RecordShiftCashMovementRequest request,
  ) async {
    try {
      final kind = ShiftCashMovementKind.fromApi(request.kind);
      if (kind == null) {
        return ApiFailure(
          const ApiErrorBody(
            code: 'VALIDACION',
            message: 'Tipo de movimiento inválido',
          ),
          statusCode: 400,
        );
      }
      final movement = await _recordCashMovement(
        RecordShiftCashMovementInput(
          storeId: storeId,
          shiftId: shiftId,
          kind: kind,
          amountClp: request.amountClp,
          note: request.note,
        ),
      );
      return ApiSuccess(
        ShiftCashMovementResponse(
          id: movement.id,
          shiftId: movement.shiftId,
          kind: movement.kind.apiValue,
          amountClp: movement.amountClp,
          note: movement.note,
          createdAt: movement.createdAt.toUtc().toIso8601String(),
          actorUserId: movement.actorUserId,
        ),
        statusCode: 201,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }

  Future<ApiResult<ListShiftCashMovementsResponse>> listCashMovements(
    StoreId storeId,
    ShiftId shiftId,
  ) async {
    try {
      final items = await _listCashMovements(storeId, shiftId);
      return ApiSuccess(
        ListShiftCashMovementsResponse(
          items: items
              .map(
                (m) => ShiftCashMovementResponse(
                  id: m.id,
                  shiftId: m.shiftId,
                  kind: m.kind.apiValue,
                  amountClp: m.amountClp,
                  note: m.note,
                  createdAt: m.createdAt.toUtc().toIso8601String(),
                  actorUserId: m.actorUserId,
                ),
              )
              .toList(),
        ),
        statusCode: 200,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }
}