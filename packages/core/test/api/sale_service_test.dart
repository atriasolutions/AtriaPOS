import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:test/test.dart';

import '../support/collaborator_fixtures.dart';

void main() {
  const storeId = 't1';
  late ProductRepository products;
  late CartRepository carts;
  late SaleRepository sales;
  late StockMovementRepository movements;
  late ShiftRepository shifts;
  late CollaboratorRepository collaborators;
  late ShiftService shiftService;
  late ProductService productService;
  late SaleService saleService;

  setUp(() async {
    products = InMemoryProductRepository();
    carts = InMemoryCartRepository();
    sales = InMemorySaleRepository();
    movements = InMemoryStockMovementRepository();
    shifts = InMemoryShiftRepository();
    collaborators = InMemoryCollaboratorRepository();
    await seedDefaultSeller(collaborators, storeId);
    shiftService = ShiftService(
      shiftRepository: shifts,
      saleRepository: sales,
      cartRepository: carts,
    );
    productService = ProductService(repository: products);
    saleService = SaleService(
      cartRepository: carts,
      productRepository: products,
      saleRepository: sales,
      stockMovementRepository: movements,
      shiftRepository: shifts,
      collaboratorRepository: collaborators,
    );
  });

  Future<void> openTurn() async {
    await shiftService.openShift(
      storeId,
      const OpenShiftRequest(openingCashClp: 50000),
    );
  }

  Future<String> setupPanCart() async {
    await openTurn();
    await productService.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 10,
      ),
    );
    final create = await saleService.createCart(storeId);
    final cartId = (create as ApiSuccess<CreateCartResponse>).data.cartId;
    final search = await productService.searchProducts(storeId, 'Pan');
    final productId =
        (search as ApiSuccess<SearchProductsResponse>).data.items.first.id;
    await saleService.addLine(
      storeId,
      cartId,
      AddCartLineRequest(productId: productId, quantity: 2),
    );
    return cartId;
  }

  test('checkout SC-031-02 carro vacío → 400 VALIDACION', () async {
    await openTurn();
    final create = await saleService.createCart(storeId);
    final cartId = (create as ApiSuccess<CreateCartResponse>).data.cartId;
    final result = await saleService.checkout(
      storeId,
      cartId,
      const CheckoutRequest(
        sellerCode: 'V01',
        payments: [CheckoutPaymentDto(method: 'EFECTIVO', amountClp: 100)],
        changeClp: 0,
      ),
    );
    expect(result, isA<ApiFailure<CheckoutResponse>>());
    expect((result as ApiFailure<CheckoutResponse>).error.code, 'VALIDACION');
  });

  test('checkout SC-031-03 stock insuficiente → 409', () async {
    await openTurn();
    await productService.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Pan',
        salePriceClp: 500,
        initialStock: 1,
      ),
    );
    final create = await saleService.createCart(storeId);
    final cartId = (create as ApiSuccess<CreateCartResponse>).data.cartId;
    final search = await productService.searchProducts(storeId, 'Pan');
    final productId =
        (search as ApiSuccess<SearchProductsResponse>).data.items.first.id;
    await saleService.addLine(
      storeId,
      cartId,
      AddCartLineRequest(productId: productId, quantity: 2),
    );
    final result = await saleService.checkout(
      storeId,
      cartId,
      const CheckoutRequest(
        sellerCode: 'V01',
        payments: [CheckoutPaymentDto(method: 'EFECTIVO', amountClp: 1000)],
        changeClp: 0,
      ),
    );
    expect(result, isA<ApiFailure<CheckoutResponse>>());
    final failure = result as ApiFailure<CheckoutResponse>;
    expect(failure.statusCode, 409);
    expect(failure.error.code, 'STOCK_INSUFICIENTE');
  });

  test('checkout SC-031-04 pago insuficiente → 400', () async {
    final cartId = await setupPanCart();
    final result = await saleService.checkout(
      storeId,
      cartId,
      const CheckoutRequest(
        sellerCode: 'V01',
        payments: [CheckoutPaymentDto(method: 'EFECTIVO', amountClp: 500)],
        changeClp: 0,
      ),
    );
    expect(result, isA<ApiFailure<CheckoutResponse>>());
    expect((result as ApiFailure<CheckoutResponse>).error.code, 'VALIDACION');
  });

  test('checkout SC-031-05 sin turno → 403 TURNO_CERRADO', () async {
    final cartId = await setupPanCart();
    final noShiftSales = InMemorySaleRepository();
    final noShiftService = SaleService(
      cartRepository: carts,
      productRepository: products,
      saleRepository: noShiftSales,
      stockMovementRepository: movements,
      shiftRepository: InMemoryShiftRepository(),
      collaboratorRepository: collaborators,
    );
    final result = await noShiftService.checkout(
      storeId,
      cartId,
      const CheckoutRequest(
        sellerCode: 'V01',
        payments: [CheckoutPaymentDto(method: 'EFECTIVO', amountClp: 1000)],
        changeClp: 0,
      ),
    );
    expect(result, isA<ApiFailure<CheckoutResponse>>());
    final failure = result as ApiFailure<CheckoutResponse>;
    expect(failure.statusCode, 403);
    expect(failure.error.code, 'TURNO_CERRADO');
  });

  test('checkout SC-031-01', () async {
    final cartId = await setupPanCart();
    final result = await saleService.checkout(
      storeId,
      cartId,
      const CheckoutRequest(
        sellerCode: 'V01',
        payments: [CheckoutPaymentDto(method: 'EFECTIVO', amountClp: 1000)],
        changeClp: 0,
      ),
    );
    expect(result, isA<ApiSuccess<CheckoutResponse>>());
    final success = result as ApiSuccess<CheckoutResponse>;
    expect(success.data.totalClp, 1000);
    expect(success.data.sellerCode, '');
    expect(success.data.dteStatus, 'EMITIDA');
    expect(success.data.folio, isNotNull);
    final search = await productService.searchProducts(storeId, 'Pan');
    final stock =
        (search as ApiSuccess<SearchProductsResponse>).data.items.first.stock;
    expect(stock, 8);
  });

  test('SC-181-05 checkout incluye alertas RF-022 si queda bajo umbral', () async {
    await openTurn();
    await productService.createProduct(
      storeId,
      const CreateProductRequest(
        name: 'Margarina',
        salePriceClp: 900,
        initialStock: 6,
      ),
    );
    final create = await saleService.createCart(storeId);
    final cartId = (create as ApiSuccess<CreateCartResponse>).data.cartId;
    final search = await productService.searchProducts(storeId, 'Margarina');
    final productId =
        (search as ApiSuccess<SearchProductsResponse>).data.items.first.id;
    await saleService.addLine(
      storeId,
      cartId,
      AddCartLineRequest(productId: productId, quantity: 2),
    );
    final result = await saleService.checkout(
      storeId,
      cartId,
      const CheckoutRequest(
        sellerCode: 'V01',
        payments: [CheckoutPaymentDto(method: 'EFECTIVO', amountClp: 1800)],
        changeClp: 0,
      ),
    );
    expect(result, isA<ApiSuccess<CheckoutResponse>>());
    final alerts =
        (result as ApiSuccess<CheckoutResponse>).data.lowStockAlertsAfterSale;
    expect(alerts, hasLength(1));
    expect(alerts.single.productId, productId);
    expect(alerts.single.stock, 4);
  });

  test('SC-178-API-01 applyPromotion descuento en carrito', () async {
    final cartId = await setupPanCart();
    final cartView =
        await saleService.getCart(storeId, cartId) as ApiSuccess<CartResponse>;
    final lineId = cartView.data.lines.first.lineId;
    final applied = await saleService.applyPromotion(
      storeId,
      cartId,
      ApplyCartPromotionRequest.linePercent(
        lineId: lineId,
        promoId: 'pct10',
        percent: 10,
      ),
    );
    expect(applied, isA<ApiSuccess<CartResponse>>());
    expect(
      (applied as ApiSuccess<CartResponse>).data.totalClp,
      900,
    );
    expect(applied.data.lines.first.discountClp, 100);
  });

  test('SC-231-API-01 hold y listHeldCarts', () async {
    final cartId = await setupPanCart();
    final held = await saleService.holdCart(
      storeId,
      cartId,
      const HoldCartRequest(label: 'Cola'),
    );
    expect(held, isA<ApiSuccess<CartResponse>>());
    expect((held as ApiSuccess<CartResponse>).data.status, 'HELD');
    final list = await saleService.listHeldCarts(storeId);
    expect(list, isA<ApiSuccess<ListHeldCartsResponse>>());
    final items = (list as ApiSuccess<ListHeldCartsResponse>).data.items;
    expect(items, hasLength(1));
    expect(items.single.label, 'Cola');
    final resumed = await saleService.resumeHeldCart(storeId, cartId);
    expect((resumed as ApiSuccess<CartResponse>).data.status, 'OPEN');
  });
}