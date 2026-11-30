import '../application/application.dart';
import '../domain/domain.dart';
import 'api_error.dart';
import 'api_result.dart';
import 'payment_terminal_dtos.dart';

class PaymentTerminalService {
  factory PaymentTerminalService({
    PaymentTerminalGateway? gateway,
    StoreRepository? storeRepository,
    SessionProvider? sessionProvider,
  }) {
    final stores = storeRepository ?? InMemoryStoreRepository();
    final sessions =
        sessionProvider ?? InMemorySessionProvider.supervisor();
    final terminal = gateway ?? FakePaymentTerminalGateway();
    return PaymentTerminalService._(
      ChargePaymentTerminal(terminal, stores, sessions),
    );
  }

  PaymentTerminalService._(this._charge);

  final ChargePaymentTerminal _charge;

  Future<ApiResult<PaymentTerminalChargeResponse>> chargeTerminal(
    StoreId storeId,
    ChargeTerminalRequest request,
  ) async {
    try {
      PaymentMethod? hint;
      final raw = request.paymentMethodHint?.trim().toUpperCase();
      if (raw != null && raw.isNotEmpty) {
        hint = PaymentMethod.fromApi(raw);
      }
      final result = await _charge(
        ChargePaymentTerminalInput(
          storeId: storeId,
          saleDraftId: request.saleDraftId,
          amountClp: request.amountClp,
          paymentMethodHint: hint,
        ),
      );
      return ApiSuccess(
        PaymentTerminalChargeResponse(
          status: 'APROBADO',
          voucherRef: result.voucherRef,
          authorizedAmountClp: result.authorizedAmountClp,
          cardBrand: result.cardBrand,
        ),
        statusCode: 200,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on PaymentTerminalRejectedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 402,
      );
    } on PaymentTerminalTimeoutFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 504,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 404,
      );
    } on CredentialFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    }
  }
}