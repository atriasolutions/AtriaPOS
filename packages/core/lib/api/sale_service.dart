import '../application/application.dart';
import '../domain/domain.dart';
import 'api_error.dart';
import 'api_result.dart';
import 'product_dtos.dart';
import 'sale_dtos.dart';

class SaleService {
  factory SaleService({
    CartRepository? cartRepository,
    ProductRepository? productRepository,
    SaleRepository? saleRepository,
    StockMovementRepository? stockMovementRepository,
    ProductLotStockRepository? productLotStockRepository,
    ShiftRepository? shiftRepository,
    DteGateway? dteGateway,
    DteQueueRepository? dteQueueRepository,
    SessionProvider? sessionProvider,
    CollaboratorRepository? collaboratorRepository,
    StoreRepository? storeRepository,
    ProductExchangeRepository? productExchangeRepository,
    CreditNoteRepository? creditNoteRepository,
    TrustedClock? clock,
    InvoiceCustomerRepository? invoiceCustomerRepository,
    SaleEmittedComplementPort? saleEmittedComplementPort,
    BoletaDeliveryPort? boletaDeliveryPort,
  }) {
    final carts = cartRepository ?? InMemoryCartRepository();
    final trustedClock = clock ?? MutableTrustedClock();
    final products = productRepository ?? InMemoryProductRepository();
    final sales = saleRepository ?? InMemorySaleRepository();
    final exchanges =
        productExchangeRepository ?? InMemoryProductExchangeRepository();
    final creditNotes = creditNoteRepository ?? InMemoryCreditNoteRepository();
    final movements =
        stockMovementRepository ?? InMemoryStockMovementRepository();
    final lotStock =
        productLotStockRepository ?? InMemoryProductLotStockRepository();
    final shifts = shiftRepository ?? InMemoryShiftRepository();
    final collaborators =
        collaboratorRepository ?? InMemoryCollaboratorRepository();
    final stores = storeRepository ?? InMemoryStoreRepository();
    final dte = dteGateway ?? FakeDteGateway();
    final dteQueue = dteQueueRepository ?? InMemoryDteQueueRepository();
    final sessions = sessionProvider ?? InMemorySessionProvider.supervisor();
    final delivery = boletaDeliveryPort ?? const NoOpBoletaDeliveryPort();
    return SaleService._(
      carts,
      products,
      sales,
      movements,
      lotStock,
      shifts,
      collaborators,
      stores,
      dte,
      dteQueue,
      sessions,
      trustedClock,
      exchanges,
      creditNotes,
      invoiceCustomerRepository,
      saleEmittedComplementPort,
      delivery,
    );
  }

  SaleService._(
    CartRepository carts,
    ProductRepository products,
    SaleRepository sales,
    StockMovementRepository movements,
    ProductLotStockRepository lotStock,
    ShiftRepository shifts,
    CollaboratorRepository collaborators,
    StoreRepository stores,
    DteGateway dte,
    DteQueueRepository dteQueue,
    SessionProvider sessions,
    TrustedClock clock,
    ProductExchangeRepository exchanges,
    CreditNoteRepository creditNotes,
    InvoiceCustomerRepository? invoiceCustomerRepository,
    SaleEmittedComplementPort? saleEmittedComplementPort,
    BoletaDeliveryPort boletaDeliveryPort,
  ) : _createCart = CreateCart(carts, shifts, sessions),
      _addLine = AddCartLine(carts, products, sessions),
      _updateLine = UpdateCartLineQuantity(carts, sessions),
      _removeLine = RemoveCartLine(carts, sessions),
      _getCart = GetCart(carts, sessions),
      _applyPromotions = ApplyPromotions(carts, sessions),
      _listLowStockAlerts = ListLowStockAlerts(products, sessions),
      invoiceCustomers = invoiceCustomerRepository,
      _listInvoiceCustomers = invoiceCustomerRepository != null
          ? ListInvoiceCustomers(invoiceCustomerRepository, sessions)
          : null,
      _checkout = ConfirmCheckout(
        carts,
        products,
        sales,
        movements,
        shifts,
        collaborators,
        stores,
        dte,
        dteQueue,
        sessions,
        clock,
        invoiceCustomerRepository,
        lotStock,
        saleEmittedComplementPort,
      ),
      _voidSale = VoidSale(
        sales,
        products,
        movements,
        shifts,
        dteQueue,
        sessions,
        lotStock,
      ),
      _listShiftSales = ListShiftSales(sales, shifts, sessions),
      _registerProductExchange = RegisterProductExchange(
        sales,
        products,
        movements,
        shifts,
        exchanges,
        creditNotes,
        sessions,
        clock,
      ),
      _getSaleProductExchangeContext = GetSaleProductExchangeContext(
        sales,
        shifts,
        exchanges,
        sessions,
      ),
      _issueCreditNote = IssueCreditNote(
        sales,
        products,
        movements,
        shifts,
        creditNotes,
        dte,
        dteQueue,
        sessions,
        clock,
      ),
      _holdCart = HoldCart(carts, shifts, sessions),
      _resumeHeldCart = ResumeHeldCart(carts, shifts, sessions),
      _listHeldCarts = ListHeldCarts(carts, shifts, sessions),
      _sendBoleta = SendSaleBoleta(sales, boletaDeliveryPort, sessions),
      _sales = sales;

  final CreateCart _createCart;
  final SaleRepository _sales;
  final AddCartLine _addLine;
  final UpdateCartLineQuantity _updateLine;
  final RemoveCartLine _removeLine;
  final GetCart _getCart;
  final ApplyPromotions _applyPromotions;
  final ListLowStockAlerts _listLowStockAlerts;
  final ConfirmCheckout _checkout;
  final VoidSale _voidSale;
  final ListShiftSales _listShiftSales;
  final RegisterProductExchange _registerProductExchange;
  final GetSaleProductExchangeContext _getSaleProductExchangeContext;
  final IssueCreditNote _issueCreditNote;
  final HoldCart _holdCart;
  final ResumeHeldCart _resumeHeldCart;
  final ListHeldCarts _listHeldCarts;
  final SendSaleBoleta _sendBoleta;
  final ListInvoiceCustomers? _listInvoiceCustomers;

  Future<ApiResult<CreateCartResponse>> createCart(StoreId storeId) async {
    try {
      final cart = await _createCart(storeId);
      return ApiSuccess(CreateCartResponse(cartId: cart.id), statusCode: 201);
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
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<CartResponse>> holdCart(
    StoreId storeId,
    CartId cartId, [
    HoldCartRequest request = const HoldCartRequest(),
  ]) async {
    try {
      final cart = await _holdCart(storeId, cartId, label: request.label);
      final view = await _getCart(storeId, cart.id);
      return ApiSuccess(_toCartResponse(view), statusCode: 200);
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on ConflictFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 409,
      );
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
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
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<CartResponse>> resumeHeldCart(
    StoreId storeId,
    CartId cartId,
  ) async {
    try {
      final cart = await _resumeHeldCart(storeId, cartId);
      final view = await _getCart(storeId, cart.id);
      return ApiSuccess(_toCartResponse(view), statusCode: 200);
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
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
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<ListHeldCartsResponse>> listHeldCarts(
    StoreId storeId,
  ) async {
    try {
      final carts = await _listHeldCarts(storeId);
      return ApiSuccess(
        ListHeldCartsResponse(
          items: [
            for (final c in carts)
              HeldCartItemResponse(
                cartId: c.id,
                label: c.holdLabel ?? HoldCartPolicy.defaultLabel,
                totalClp: saleTotalClp(c.lines),
                lineCount: c.lines.length,
              ),
          ],
        ),
        statusCode: 200,
      );
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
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
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<CartResponse>> getCart(
    StoreId storeId,
    CartId cartId,
  ) async {
    try {
      final view = await _getCart(storeId, cartId);
      return ApiSuccess(_toCartResponse(view), statusCode: 200);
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
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<CartResponse>> addLine(
    StoreId storeId,
    CartId cartId,
    AddCartLineRequest request,
  ) async {
    try {
      await _addLine(
        AddCartLineInput(
          storeId: storeId,
          cartId: cartId,
          productId: request.productId,
          quantity: request.quantity,
        ),
      );
      final view = await _getCart(storeId, cartId);
      return ApiSuccess(_toCartResponse(view), statusCode: 200);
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
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<CartResponse>> updateLine(
    StoreId storeId,
    CartId cartId,
    CartLineId lineId,
    UpdateCartLineRequest request,
  ) async {
    try {
      await _updateLine(storeId, cartId, lineId, request.quantity);
      final view = await _getCart(storeId, cartId);
      return ApiSuccess(_toCartResponse(view), statusCode: 200);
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
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<CartResponse>> applyPromotion(
    StoreId storeId,
    CartId cartId,
    ApplyCartPromotionRequest request,
  ) async {
    try {
      LinePromotionSpec spec;
      switch (request.kind) {
        case ApplyCartPromotionKind.linePercent:
          final percent = request.percent;
          if (percent == null) {
            throw const ValidationFailure('Indique el porcentaje');
          }
          spec = LinePercentPromotionSpec(
            promoId: request.promoId,
            percent: percent,
          );
        case ApplyCartPromotionKind.packNxM:
          final nPaid = request.nPaid;
          final mFree = request.mFree;
          if (nPaid == null || mFree == null) {
            throw const ValidationFailure('Indique N y M del pack');
          }
          spec = PackNxMPromotionSpec(
            promoId: request.promoId,
            nPaid: nPaid,
            mFree: mFree,
          );
      }
      await _applyPromotions(
        ApplyPromotionsInput(
          storeId: storeId,
          cartId: cartId,
          promotions: [
            ApplyLinePromotionInput(lineId: request.lineId, spec: spec),
          ],
        ),
      );
      final view = await _getCart(storeId, cartId);
      return ApiSuccess(_toCartResponse(view), statusCode: 200);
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
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<void>> removeLine(
    StoreId storeId,
    CartId cartId,
    CartLineId lineId,
  ) async {
    try {
      await _removeLine(storeId, cartId, lineId);
      return ApiSuccess<void>(null, statusCode: 204);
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
    } on SessionExpiredFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 401,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  final InvoiceCustomerRepository? invoiceCustomers;

  Future<ApiResult<ListInvoiceCustomersResponse>> listInvoiceCustomers(
    StoreId storeId,
  ) async {
    final list = _listInvoiceCustomers;
    if (list == null) {
      return ApiSuccess(
        const ListInvoiceCustomersResponse(items: []),
        statusCode: 200,
      );
    }
    try {
      final items = await list(storeId);
      return ApiSuccess(
        ListInvoiceCustomersResponse(
          items: [
            for (final r in items)
              InvoiceCustomerItemResponse(
                rut: r.rut,
                businessName: r.businessName,
                giro: r.giro,
                email: r.email,
                address: r.address,
                city: r.city,
                commune: r.commune,
                phone: r.phone,
              ),
          ],
        ),
        statusCode: 200,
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

  Future<SaleInvoiceReceiver?> findInvoiceCustomer(
    StoreId storeId,
    String rutRaw,
  ) async {
    final repo = invoiceCustomers;
    if (repo == null || !RutChile.isValid(rutRaw)) return null;
    return repo.findByRut(storeId, RutChile.formatDisplay(rutRaw));
  }

  Future<ApiResult<CheckoutResponse>> checkout(
    StoreId storeId,
    CartId cartId,
    CheckoutRequest request,
  ) async {
    try {
      final payments = request.payments
          .map(
            (p) => CheckoutPaymentInput(
              method: PaymentMethod.fromApi(p.method),
              amountClp: p.amountClp,
            ),
          )
          .toList();
      final documentKind = CheckoutDocumentKind.fromApi(request.documentType);
      final receiverDto = request.invoiceReceiver;
      final result = await _checkout(
        ConfirmCheckoutInput(
          storeId: storeId,
          cartId: cartId,
          sellerCode: request.sellerCode,
          payments: payments,
          changeClp: request.changeClp,
          documentKind: documentKind,
          invoiceReceiver: receiverDto == null
              ? null
              : ConfirmCheckoutInvoiceReceiverInput(
                  rut: receiverDto.rut,
                  businessName: receiverDto.businessName,
                  giro: receiverDto.giro,
                  email: receiverDto.email,
                  address: receiverDto.address,
                  city: receiverDto.city,
                  commune: receiverDto.commune,
                  phone: receiverDto.phone,
                ),
        ),
      );
      final stored = await _sales.findById(storeId, result.saleId);
      final paymentDtos = stored == null
          ? request.payments
          : stored.payments
                .map(
                  (p) => CheckoutPaymentDto(
                    method: p.method.apiValue,
                    amountClp: p.amountClp,
                  ),
                )
                .toList();
      final lineProductIds =
          stored?.lines.map((l) => l.productId).toList() ?? const <String>[];
      final lowStockTriggered = lineProductIds.isEmpty
          ? const <LowStockAlertItem>[]
          : await _listLowStockAlerts.forProductIds(storeId, lineProductIds);
      return ApiSuccess(
        CheckoutResponse(
          saleId: result.saleId,
          totalClp: result.totalClp,
          sellerCode: result.sellerCode,
          dteStatus: result.dteStatus.apiValue,
          createdAt: result.createdAt.toUtc().toIso8601String(),
          payments: paymentDtos,
          changeClp: stored?.changeClp ?? request.changeClp,
          folio: result.folio,
          pdfUrl: result.pdfUrl,
          documentType: result.dteDocumentType,
          lowStockAlertsAfterSale: lowStockTriggered
              .map(
                (i) => LowStockAlertItemResponse(
                  productId: i.productId,
                  name: i.name,
                  stock: i.stock,
                  lowStockThreshold: i.lowStockThreshold,
                  salePriceClp: i.salePriceClp,
                ),
              )
              .toList(),
        ),
        statusCode: 201,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on InsufficientStockFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 409,
      );
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    }
  }

  Future<ApiResult<ListShiftSalesResponse>> listShiftSales(
    StoreId storeId,
  ) async {
    try {
      final items = await _listShiftSales(storeId);
      return ApiSuccess(
        ListShiftSalesResponse(
          items: items
              .map(
                (i) => ShiftSaleItemResponse(
                  saleId: i.saleId,
                  totalClp: i.totalClp,
                  status: i.status.apiValue,
                  dteStatus: i.dteStatus.apiValue,
                  folio: i.folio,
                  sellerCode: i.sellerCode,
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
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    }
  }

  Future<ApiResult<SaleProductExchangeContextResponse>>
  getSaleProductExchangeContext(StoreId storeId, SaleId saleId) async {
    try {
      final ctx = await _getSaleProductExchangeContext(storeId, saleId);
      return ApiSuccess(
        SaleProductExchangeContextResponse(
          saleId: ctx.saleId,
          status: ctx.status.apiValue,
          dteStatus: ctx.dteStatus.apiValue,
          lines: [
            for (final line in ctx.lines)
              SaleProductExchangeLineDto(
                productId: line.productId,
                productName: line.productName,
                quantity: line.quantity,
                unitPriceClp: line.unitPriceClp,
                returnedQuantity: line.returnedQuantity,
                availableQuantity: line.availableQuantity,
              ),
          ],
        ),
        statusCode: 200,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    }
  }

  Future<ApiResult<IssueCreditNoteResponse>> issueCreditNote(
    StoreId storeId,
    SaleId saleId,
    IssueCreditNoteRequest request,
  ) async {
    try {
      final result = await _issueCreditNote(
        IssueCreditNoteInput(
          storeId: storeId,
          saleId: saleId,
          lines: [
            for (final line in request.lines)
              IssueCreditNoteLineInput(
                productId: line.productId,
                quantity: line.quantity,
              ),
          ],
        ),
      );
      final note = result.creditNote;
      return ApiSuccess(
        IssueCreditNoteResponse(
          creditNoteId: note.id,
          folio: note.folio,
          dteStatus: note.dteStatus.apiValue,
          creditedClp: note.totalClp,
          saleStatus: result.sale.status.apiValue,
          returnedLines: [
            for (final line in result.returnedLines)
              IssueCreditNoteReturnedLineDto(
                productId: line.productId,
                quantity: line.quantity,
                stockAfter: line.stockAfter,
              ),
          ],
        ),
        statusCode: 201,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on ConflictFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 409,
      );
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    }
  }

  Future<ApiResult<RegisterProductExchangeResponse>> registerProductExchange(
    StoreId storeId,
    SaleId saleId,
    RegisterProductExchangeRequest request,
  ) async {
    try {
      ProductExchangePaymentInput? paymentInput;
      final dto = request.differencePayment;
      if (dto != null) {
        paymentInput = ProductExchangePaymentInput(
          method: PaymentMethod.fromApi(dto.method),
          amountClp: dto.amountClp,
        );
      }
      final result = await _registerProductExchange(
        RegisterProductExchangeInput(
          storeId: storeId,
          saleId: saleId,
          returnProductId: request.returnProductId,
          returnQuantity: request.returnQuantity,
          newProductId: request.newProductId,
          newQuantity: request.newQuantity,
          differencePayment: paymentInput,
          creditNoteId: request.creditNoteId,
        ),
      );
      final exchange = result.exchange;
      return ApiSuccess(
        RegisterProductExchangeResponse(
          exchangeId: exchange.id,
          newSaleId: exchange.newSaleId,
          creditClp: exchange.creditClp,
          chargeClp: exchange.chargeClp,
          differenceClp: exchange.differenceClp,
          returnProductStock: result.returnProductStock,
          newProductStock: result.newProductStock,
          creditNoteId: exchange.creditNoteId,
        ),
        statusCode: 201,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on ConflictFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 409,
      );
    } on InsufficientStockFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 409,
      );
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    }
  }

  Future<ApiResult<SendBoletaDeliveryResponse>> sendBoletaDelivery(
    StoreId storeId,
    SaleId saleId,
    SendBoletaDeliveryRequest request,
  ) async {
    try {
      final channel = BoletaDeliveryChannel.tryFromApi(request.channel);
      if (channel == null) {
        throw const ValidationFailure('Canal de envío inválido');
      }
      final result = await _sendBoleta(
        SendSaleBoletaInput(
          storeId: storeId,
          saleId: saleId,
          channel: channel,
          destination: request.destination,
        ),
      );
      return ApiSuccess(
        SendBoletaDeliveryResponse(
          channel: result.channel.apiValue,
          destination: result.destination,
        ),
        statusCode: 200,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    }
  }

  Future<ApiResult<VoidSaleResponse>> voidSale(
    StoreId storeId,
    SaleId saleId,
  ) async {
    try {
      final sale = await _voidSale(storeId, saleId);
      return ApiSuccess(
        VoidSaleResponse(saleId: sale.id, status: sale.status.apiValue),
        statusCode: 200,
      );
    } on ForbiddenFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on ValidationFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 400,
      );
    } on ConflictFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 409,
      );
    } on TurnClosedFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message),
        statusCode: 403,
      );
    } on NotFoundFailure catch (e) {
      return ApiFailure(
        ApiErrorBody(code: e.code, message: e.message, details: e.details),
        statusCode: 404,
      );
    }
  }

  CartResponse _toCartResponse(CartView view) => CartResponse(
    cartId: view.cart.id,
    totalClp: view.totalClp,
    status: switch (view.cart.status) {
      CartStatus.open => 'OPEN',
      CartStatus.completed => 'COMPLETED',
      CartStatus.held => 'HELD',
      CartStatus.discarded => 'DISCARDED',
    },
    holdLabel: view.cart.holdLabel,
    lines: view.cart.lines
        .map(
          (l) => CartLineResponse(
            lineId: l.lineId,
            productId: l.productId,
            name: l.productName,
            quantity: l.quantity,
            unitPriceClp: l.unitPriceClp,
            discountClp: l.discountClp,
            promoId: l.promoId,
          ),
        )
        .toList(),
  );
}
