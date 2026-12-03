import 'dart:async';

import 'package:core/api/api.dart';
import 'package:core/application/print_sale_receipt.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../di/pos_composition.dart';
import '../util/api_failure_handler.dart';
import 'close_shift_screen.dart';
import '../scanner/ble_central_scanner_ingress.dart';
import '../scanner/scanner_connection_state.dart';
import '../screens/product_stock_list_screen.dart';
import '../widgets/atria_bordered_panel.dart';
import '../widgets/atria_sale_top_bar.dart';
import '../widgets/cart_line_promo_dialog.dart';
import '../widgets/checkout_panel.dart';
import '../widgets/companion_qr_panel.dart';
import '../widgets/low_stock_alerts_sheet.dart';
import '../widgets/product_photo_widgets.dart';

class SaleScreen extends StatefulWidget {
  const SaleScreen({
    super.key,
    required this.composition,
    this.lastShiftOpenedAt,
  });

  final PosComposition composition;
  final String? lastShiftOpenedAt;

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  final _searchController = TextEditingController();
  String? _cartId;
  CartResponse? _cart;
  List<ProductSearchItem> _searchResults = [];
  bool _loading = false;
  StreamSubscription<String>? _scanSub;
  StreamSubscription<ScannerConnectionState>? _scannerStateSub;
  ScannerConnectionState _scannerState = ScannerConnectionState.disconnected;
  PosTemplateId _templateId = PosTemplateId.atriaPos;
  Store? _activeStore;
  bool _templateResolved = false;
  List<LowStockAlertItemResponse> _lowStockAlerts = [];
  Set<String> _lowStockProductIds = {};
  List<StoreProductCategoryItemResponse> _storeCategories = const [];
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    unawaited(_bootstrapSaleScreen());
  }

  Future<void> _bootstrapSaleScreen() async {
    await _loadTemplateId();
    if (!mounted) return;
    setState(() => _templateResolved = true);
    await _ensureCart();
    await _refreshLowStockAlerts();
    await _loadStoreCategories();
    _scanSub = widget.composition.scannerIngress.scans.listen(_onScan);
    unawaited(widget.composition.scannerIngress.start());
    final ble = _bleIngress;
    if (ble != null) {
      _scannerStateSub = ble.connectionState.listen((s) {
        if (!mounted) return;
        setState(() => _scannerState = s);
        if (s == ScannerConnectionState.error) {
          final message = ble.pairingErrorMessage;
          if (message != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          }
        }
      });
    }
  }

  Future<void> _changeSession() async {
    final result = await widget.composition.authService.endSession(
      widget.composition.requireStoreId,
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<void>():
        setState(() {
          _cartId = null;
          _cart = null;
          _searchResults = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sesión cerrada. El carrito local se reinició. Inicie sesión.',
            ),
          ),
        );
        widget.composition.notifySessionExpired();
      case ApiFailure<void>(error: final e):
        if (handleApiFailure(context, widget.composition, e)) return;
        if (e.code == 'VALIDACION') {
          await showDialog<void>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Cambiar sesión'),
              content: Text(e.message),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  key: const Key('change_session_open_close_shift'),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            CloseShiftScreen(composition: widget.composition),
                      ),
                    );
                  },
                  child: const Text('Ir a cerrar caja'),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.message)));
        }
    }
  }

  Future<void> _loadTemplateId() async {
    final store = await widget.composition.resolveActiveStore();
    if (!mounted) return;
    setState(() {
      _activeStore = store;
      _templateId = store?.posTemplateId ?? PosTemplateId.atriaPos;
    });
  }

  Future<void> _reloadStoreConfig() => _loadTemplateId();

  Future<void> _onMenuReturned() async {
    await _reloadStoreConfig();
    await _refreshLowStockAlerts();
  }

  Future<void> _refreshLowStockAlerts() async {
    final role = widget.composition.sessionProvider.current?.role;
    if (role == null || !AuthPolicy.allows(role, Permission.consultarStock)) {
      if (!mounted) return;
      setState(() {
        _lowStockAlerts = [];
        _lowStockProductIds = {};
      });
      return;
    }
    final result = await widget.composition.productService.listLowStockAlerts(
      widget.composition.requireStoreId,
    );
    if (!mounted) return;
    if (result case ApiSuccess<LowStockAlertsResponse>(data: final data)) {
      setState(() {
        _lowStockAlerts = data.items;
        _lowStockProductIds = data.items.map((i) => i.productId).toSet();
      });
    }
  }

  Future<void> _openLowStockAlerts() async {
    if (_lowStockAlerts.isEmpty) return;
    await showLowStockAlertsSheet(context, _lowStockAlerts);
  }

  PosTemplate get _effectiveTemplate {
    final store = _activeStore;
    if (store != null) {
      return widget.composition.effectiveTemplateForStore(store);
    }
    return PosTemplateRegistry.resolve(_templateId).toPosTemplate();
  }

  List<PosMenuEntry> _visibleMenuEntries(UserRole? role) {
    if (role == null) return const [];
    final store = _activeStore;
    if (store != null) {
      return PosMenuPolicy.visibleForStore(role, store);
    }
    return PosMenuPolicy.visibleForTemplateId(role, _templateId);
  }

  BleCentralScannerIngress? get _bleIngress {
    final ingress = widget.composition.scannerIngress;
    return ingress is BleCentralScannerIngress ? ingress : null;
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _scannerStateSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onScan(String raw) async {
    if (!widget.composition.scanDedupGate.shouldProcess(raw)) return;
    _searchController.text = raw;
    await _applyBarcode(raw);
  }

  Future<void> _applyBarcode(String raw) async {
    await _search();
    if (_searchResults.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Sin productos para: $raw')));
      return;
    }
    if (_searchResults.length == 1) {
      await _addProduct(_searchResults.first);
    }
  }

  Future<void> _printReceipt(
    String saleId, {
    BuildContext? snackContext,
  }) async {
    final storeId = widget.composition.requireStoreId;
    try {
      final result = await widget.composition.printSaleReceipt(
        PrintSaleReceiptInput(storeId: storeId, saleId: saleId),
      );
      if (!result.ok) {
        final ctx = snackContext;
        if (ctx != null && ctx.mounted) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              key: const Key('receipt_print_failed_snackbar'),
              content: Text(
                'No se pudo imprimir: ${result.message ?? 'error desconocido'}',
              ),
            ),
          );
        }
      }
    } on Object catch (e) {
      final ctx = snackContext;
      if (ctx != null && ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(
          SnackBar(
            key: const Key('receipt_print_failed_snackbar'),
            content: Text('No se pudo imprimir: $e'),
          ),
        );
      }
    }
  }

  Future<void> _openProductStock() async {
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProductStockListScreen(composition: widget.composition),
      ),
    );
    if (mounted) {
      await _onMenuReturned();
    }
  }

  Future<void> _openCompanionQr() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Escáner celular (Wi‑Fi) — Vender'),
        content: SizedBox(
          width: 320,
          child: SingleChildScrollView(
            child: CompanionQrPanel(
              composition: widget.composition,
              mode: CompanionMode.vender,
              qrKey: const Key('companion_qr_vender'),
              statusKey: const Key('companion_lan_status'),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _openScannerPairing() async {
    final ble = _bleIngress;
    if (ble == null) return;
    final code = ble.pairingCode ?? ble.generatePairingCode();
    unawaited(ble.startPairing(pairingCode: code));
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Pareo escáner'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Ingrese este código en la app escáner del teléfono:'),
              const SizedBox(height: 12),
              Text(
                code,
                key: const Key('scanner_pairing_code'),
                style: Theme.of(ctx).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              if (_scannerState == ScannerConnectionState.connected)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Escáner conectado',
                    key: Key('scanner_status_connected'),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  String _scannerStatusLabel() {
    switch (_scannerState) {
      case ScannerConnectionState.connected:
        return 'Conectado';
      case ScannerConnectionState.scanning:
        return 'Buscando…';
      case ScannerConnectionState.connecting:
        return 'Conectando…';
      case ScannerConnectionState.error:
        return 'Error BLE';
      case ScannerConnectionState.disconnected:
        return 'Desconectado';
    }
  }

  Future<void> _ensureCart() async {
    if (_cartId != null) return;
    final created = await widget.composition.saleService.createCart(
      widget.composition.requireStoreId,
    );
    switch (created) {
      case ApiSuccess<CreateCartResponse>(data: final data):
        setState(() => _cartId = data.cartId);
        await _refreshCart();
      case ApiFailure<CreateCartResponse>():
        break;
    }
  }

  Future<void> _refreshCart() async {
    final cartId = _cartId;
    if (cartId == null) return;
    final result = await widget.composition.saleService.getCart(
      widget.composition.requireStoreId,
      cartId,
    );
    if (!mounted) return;
    if (result case ApiSuccess<CartResponse>(data: final data)) {
      setState(() => _cart = data);
    }
  }

  Future<void> _loadStoreCategories() async {
    final result = await widget.composition.productService
        .listStoreProductCategories(widget.composition.requireStoreId);
    if (!mounted) return;
    if (result case ApiSuccess<ListStoreProductCategoriesResponse>(
      data: final data,
    )) {
      setState(() => _storeCategories = data.items);
    }
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.length < 2 && _selectedCategoryId == null) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _loading = true);
    final result = await widget.composition.productService.searchProducts(
      widget.composition.requireStoreId,
      query,
      categoryId: _selectedCategoryId,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (result case ApiSuccess<SearchProductsResponse>(data: final data)) {
      setState(() => _searchResults = data.items);
    }
  }

  Future<void> _addProduct(ProductSearchItem product) async {
    final cartId = _cartId;
    if (cartId == null) return;
    final result = await widget.composition.saleService.addLine(
      widget.composition.requireStoreId,
      cartId,
      AddCartLineRequest(productId: product.id, quantity: 1),
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<CartResponse>():
        await _refreshCart();
      case ApiFailure<CartResponse>(error: final e):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _updateLineQuantity(String lineId, int newQuantity) async {
    final cartId = _cartId;
    if (cartId == null || newQuantity < 1) return;
    final result = await widget.composition.saleService.updateLine(
      widget.composition.requireStoreId,
      cartId,
      lineId,
      UpdateCartLineRequest(quantity: newQuantity),
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<CartResponse>():
        await _refreshCart();
      case ApiFailure<CartResponse>(error: final e):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  bool _canApplyPromotions(UserRole? role) =>
      role == UserRole.supervisor || role == UserRole.dueno;

  Future<void> _openLinePromo(String lineId) async {
    final cartId = _cartId;
    if (cartId == null) return;
    final request = await showCartLinePromoDialog(context, lineId: lineId);
    if (request == null || !mounted) return;
    final result = await widget.composition.saleService.applyPromotion(
      widget.composition.requireStoreId,
      cartId,
      request,
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<CartResponse>(data: final data):
        setState(() => _cart = data);
      case ApiFailure<CartResponse>(error: final e):
        if (handleApiFailure(context, widget.composition, e)) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _removeLine(String lineId) async {
    final cartId = _cartId;
    if (cartId == null) return;
    final result = await widget.composition.saleService.removeLine(
      widget.composition.requireStoreId,
      cartId,
      lineId,
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<void>():
        await _refreshCart();
      case ApiFailure<void>(error: final e):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _onCheckoutSuccess(
    CheckoutResponse response, {
    String? terminalVoucherRef,
  }) async {
    final printEnabled = await widget.composition
        .receiptPrintEnabledForActiveStore();
    if (printEnabled) {
      unawaited(_printReceipt(response.saleId, snackContext: context));
    }
    final folioLine = response.folio != null
        ? 'Folio: ${response.folio}'
        : null;
    final paymentLines = response.payments
        .map(
          (p) =>
              '${PaymentMethod.displayLabelForApi(p.method)}: \$${p.amountClp}',
        )
        .join('\n');
    final canSendBoleta = response.dteStatus == DteStatus.emitida.apiValue;
    var boletaChannel = BoletaDeliveryChannel.correo;
    var boletaSending = false;
    final boletaDestinationController = TextEditingController();
    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            key: const Key('checkout_result_dialog'),
            title: const Text('Venta registrada'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total: \$${response.totalClp}'),
                  if (response.payments.length > 1) ...[
                    Text(
                      paymentLines,
                      key: const Key('checkout_result_payments'),
                    ),
                  ],
                  if (response.changeClp > 0)
                    Text('Vuelto: \$${response.changeClp}'),
                  Text(
                    'Fecha: ${formatChileDateTime(DateTime.parse(response.createdAt))}',
                  ),
                  Text(
                    'Boleta: ${DteStatus.displayLabelForApi(response.dteStatus)}',
                  ),
                  if (folioLine != null) Text(folioLine),
                  Text(
                    key: const Key('checkout_sale_id_label'),
                    'Código de venta: ${response.saleId}',
                  ),
                  if (terminalVoucherRef != null &&
                      terminalVoucherRef.isNotEmpty)
                    Text(
                      key: const Key('checkout_result_voucher'),
                      'Comprobante del terminal: $terminalVoucherRef',
                    ),
                  if (response.lowStockAlertsAfterSale.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Stock bajo tras esta venta:',
                      style: Theme.of(ctx).textTheme.titleSmall,
                    ),
                    ...response.lowStockAlertsAfterSale.map(
                      (a) => Text(
                        key: Key('checkout_low_stock_alert_${a.productId}'),
                        '· ${a.name}: quedan ${a.stock} (umbral ${a.lowStockThreshold})',
                      ),
                    ),
                  ],
                  if (canSendBoleta) ...[
                    const SizedBox(height: 16),
                    Text(
                      key: const Key('checkout_boleta_delivery_section'),
                      'Enviar boleta al cliente',
                      style: Theme.of(ctx).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          key: const Key('checkout_boleta_channel_correo'),
                          label: const Text('Correo'),
                          selected:
                              boletaChannel == BoletaDeliveryChannel.correo,
                          onSelected: boletaSending
                              ? null
                              : (selected) {
                                  if (!selected) return;
                                  setState(
                                    () => boletaChannel =
                                        BoletaDeliveryChannel.correo,
                                  );
                                },
                        ),
                        ChoiceChip(
                          key: const Key('checkout_boleta_channel_whatsapp'),
                          label: const Text('WhatsApp'),
                          selected:
                              boletaChannel == BoletaDeliveryChannel.whatsapp,
                          onSelected: boletaSending
                              ? null
                              : (selected) {
                                  if (!selected) return;
                                  setState(
                                    () => boletaChannel =
                                        BoletaDeliveryChannel.whatsapp,
                                  );
                                },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('checkout_boleta_destination'),
                      controller: boletaDestinationController,
                      enabled: !boletaSending,
                      keyboardType:
                          boletaChannel == BoletaDeliveryChannel.correo
                          ? TextInputType.emailAddress
                          : TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: boletaChannel == BoletaDeliveryChannel.correo
                            ? 'Correo electrónico'
                            : 'Teléfono WhatsApp',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              if (printEnabled)
                TextButton(
                  key: const Key('checkout_reprint_receipt_button'),
                  onPressed: boletaSending
                      ? null
                      : () async {
                          await _printReceipt(
                            response.saleId,
                            snackContext: ctx,
                          );
                        },
                  child: const Text('Reimprimir ticket'),
                ),
              if (canSendBoleta)
                TextButton(
                  key: const Key('checkout_boleta_send_button'),
                  onPressed: boletaSending
                      ? null
                      : () async {
                          setState(() => boletaSending = true);
                          final result = await widget.composition.saleService
                              .sendBoletaDelivery(
                                widget.composition.requireStoreId,
                                response.saleId,
                                SendBoletaDeliveryRequest(
                                  channel: boletaChannel.apiValue,
                                  destination: boletaDestinationController.text,
                                ),
                              );
                          if (!ctx.mounted) return;
                          setState(() => boletaSending = false);
                          switch (result) {
                            case ApiSuccess<SendBoletaDeliveryResponse>():
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  key: Key('checkout_boleta_sent_snackbar'),
                                  content: Text(
                                    'Boleta enviada al cliente (registro interno).',
                                  ),
                                ),
                              );
                            case ApiFailure<SendBoletaDeliveryResponse>(
                              error: final e,
                            ):
                              if (handleApiFailure(
                                ctx,
                                widget.composition,
                                e,
                              )) {
                                return;
                              }
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(e.message)),
                              );
                          }
                        },
                  child: const Text('Enviar boleta'),
                ),
              TextButton(
                key: const Key('checkout_copy_sale_id_button'),
                onPressed: boletaSending
                    ? null
                    : () async {
                        await Clipboard.setData(
                          ClipboardData(text: response.saleId),
                        );
                        if (!ctx.mounted) return;
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            key: Key('checkout_sale_id_copied_snackbar'),
                            content: Text(
                              'Código de venta copiado al portapapeles.',
                            ),
                          ),
                        );
                      },
                child: const Text('Copiar código'),
              ),
              TextButton(
                onPressed: boletaSending ? null : () => Navigator.of(ctx).pop(),
                child: const Text('Listo'),
              ),
            ],
          ),
        ),
      );
    } finally {
      boletaDestinationController.dispose();
    }

    final created = await widget.composition.saleService.createCart(
      widget.composition.requireStoreId,
    );
    if (created case ApiSuccess<CreateCartResponse>(data: final data)) {
      setState(() {
        _cartId = data.cartId;
        _cart = null;
        _searchResults = [];
        _searchController.clear();
      });
      await _refreshCart();
    }
    await _refreshLowStockAlerts();
  }

  Future<void> _holdCurrentCart() async {
    final cartId = _cartId;
    if (cartId == null) return;
    final labelController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dejar en espera'),
        content: TextField(
          key: const Key('hold_cart_label_field'),
          controller: labelController,
          decoration: const InputDecoration(
            labelText: 'Etiqueta',
            hintText: 'En espera',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('hold_cart_confirm_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Dejar en espera'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final result = await widget.composition.saleService.holdCart(
      widget.composition.requireStoreId,
      cartId,
      HoldCartRequest(label: labelController.text),
    );
    if (!mounted) return;
    switch (result) {
      case ApiSuccess<CartResponse>():
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Carro en espera.')));
        final created = await widget.composition.saleService.createCart(
          widget.composition.requireStoreId,
        );
        if (!mounted) return;
        if (created case ApiSuccess<CreateCartResponse>(data: final data)) {
          setState(() {
            _cartId = data.cartId;
            _cart = null;
          });
          await _refreshCart();
        }
      case ApiFailure<CartResponse>(error: final err):
        if (handleApiFailure(context, widget.composition, err)) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err.message)));
    }
  }

  Future<void> _openHeldCarts() async {
    final result = await widget.composition.saleService.listHeldCarts(
      widget.composition.requireStoreId,
    );
    if (!mounted) return;
    switch (result) {
      case ApiFailure<ListHeldCartsResponse>(error: final err):
        if (handleApiFailure(context, widget.composition, err)) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err.message)));
        return;
      case ApiSuccess<ListHeldCartsResponse>(data: final data):
        if (data.items.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No hay carros en espera.')),
          );
          return;
        }
        final selected = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Retomar carro'),
            content: SizedBox(
              width: 360,
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final item in data.items)
                    ListTile(
                      key: Key('held_cart_${item.cartId}'),
                      title: Text(item.label),
                      subtitle: Text(
                        '${item.lineCount} ítems · \$${item.totalClp}',
                      ),
                      onTap: () => Navigator.of(ctx).pop(item.cartId),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
        if (selected == null || !mounted) return;
        final resumed = await widget.composition.saleService.resumeHeldCart(
          widget.composition.requireStoreId,
          selected,
        );
        if (!mounted) return;
        switch (resumed) {
          case ApiSuccess<CartResponse>(data: final cart):
            setState(() {
              _cartId = cart.cartId;
              _cart = cart;
            });
          case ApiFailure<CartResponse>(error: final err):
            if (handleApiFailure(context, widget.composition, err)) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(err.message)));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_templateResolved) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final cart = _cart;
    final session = widget.composition.sessionProvider.current;
    final role = session?.role;
    final visibleMenu = _visibleMenuEntries(role);
    final tpl = _effectiveTemplate;
    final requiresSellerCode =
        CheckoutTemplatePolicy.requiresSellerCodeTemplate(tpl);
    final allowsInvoiceCheckout =
        CheckoutTemplatePolicy.allowsInvoiceCheckoutTemplate(tpl);
    final allowsCardPayments = tpl.hasFeature(PosFeature.cardPaymentCheckout);
    final allowsTransbankTerminal = tpl.hasFeature(
      PosFeature.transbankIntegration,
    );
    final showProductStock =
        role != null && AuthPolicy.allows(role, Permission.consultarStock);
    final canApplyPromos = _canApplyPromotions(role);

    final cartHasLines = cart != null && cart.lines.isNotEmpty;
    final totalClp = cart?.totalClp ?? 0;

    Widget? scannerAction;
    if (_bleIngress != null) {
      scannerAction = TextButton.icon(
        key: const Key('scanner_connect_button'),
        onPressed: _openScannerPairing,
        icon: const Icon(Icons.bluetooth),
        label: Text('Escáner: ${_scannerStatusLabel()}'),
      );
    }

    final commandBar = AtriaSaleCommandBar(
      composition: widget.composition,
      clock: widget.composition.trustedClock,
      visibleEntries: visibleMenu,
      showProductStock: showProductStock,
      onOpenProducts: showProductStock ? _openProductStock : null,
      onChangeSession: _changeSession,
      onMenuReturned: _onMenuReturned,
      scannerAction: scannerAction,
      onCompanionQr: widget.composition.companionLanServer != null
          ? _openCompanionQr
          : null,
      lowStockAlertCount: _lowStockAlerts.length,
      onLowStockAlerts: _lowStockAlerts.isEmpty ? null : _openLowStockAlerts,
    );

    return Scaffold(
      body: SaleWorkspaceLayout(
        barLeft: commandBar.leadingSlot(context),
        barRight: commandBar.trailingSlot(context),
        bodyLeft: AtriaBorderedPanel(
          key: const Key('sale_catalog_panel'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.lastShiftOpenedAt != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    key: const Key('shift_open_time_label'),
                    'Turno abierto: ${formatChileDateTime(DateTime.parse(widget.lastShiftOpenedAt!))}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              if (_storeCategories.isNotEmpty) ...[
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        key: const Key('sale_category_filter_all'),
                        label: const Text('Todas'),
                        selected: _selectedCategoryId == null,
                        onSelected: (_) {
                          setState(() => _selectedCategoryId = null);
                          unawaited(_search());
                        },
                      ),
                      ..._storeCategories.map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: FilterChip(
                            key: Key('sale_category_filter_${c.id}'),
                            label: Text(c.name),
                            selected: _selectedCategoryId == c.id,
                            onSelected: (_) {
                              setState(() => _selectedCategoryId = c.id);
                              unawaited(_search());
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              TextField(
                key: const Key('product_search_field'),
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Buscar o escanear...',
                  suffixIcon: IconButton(
                    key: const Key('product_search_submit'),
                    icon: const Icon(Icons.search),
                    onPressed: _search,
                  ),
                ),
                autofocus: true,
                onSubmitted: (_) async {
                  final raw = _searchController.text.trim();
                  if (raw.isEmpty) return;
                  if (!widget.composition.scanDedupGate.shouldProcess(raw)) {
                    return;
                  }
                  await _applyBarcode(raw);
                },
              ),
              if (_loading) const LinearProgressIndicator(),
              if (_searchResults.isNotEmpty)
                SizedBox(
                  height: 140,
                  child: ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final p = _searchResults[index];
                      final isLow = _lowStockProductIds.contains(p.id);
                      final showPhoto =
                          p.photoLocalPath != null &&
                          p.photoLocalPath!.isNotEmpty;
                      return ListTile(
                        key: Key('product_tile_${p.id}'),
                        leading: showPhoto
                            ? ProductPhotoView(
                                composition: widget.composition,
                                productId: p.id,
                                photoLocalPath: p.photoLocalPath,
                                size: 48,
                              )
                            : null,
                        title: Row(
                          children: [
                            Expanded(child: Text(p.name)),
                            if (isLow)
                              Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Chip(
                                  key: Key('product_low_stock_badge_${p.id}'),
                                  label: const Text('Bajo'),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  labelStyle: const TextStyle(fontSize: 11),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          [
                            if (p.shortPlu != null && p.shortPlu!.isNotEmpty)
                              'PLU ${p.shortPlu}',
                            if (p.categoryName != null &&
                                p.categoryName!.isNotEmpty)
                              p.categoryName!,
                            if (p.brand != null && p.brand!.isNotEmpty)
                              p.brand!,
                            '\$${p.salePriceClp} · stock ${p.stock}',
                          ].join(' · '),
                        ),
                        onTap: () => _addProduct(p),
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    TextButton(
                      key: const Key('hold_cart_button'),
                      onPressed: cartHasLines ? _holdCurrentCart : null,
                      child: const Text('En espera'),
                    ),
                    TextButton(
                      key: const Key('resume_held_cart_button'),
                      onPressed: _openHeldCarts,
                      child: const Text('Retomar'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: !cartHasLines
                    ? Center(
                        child: Column(
                          key: const Key('sale_cart_empty_state'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 56,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'El carrito está vacío.',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Busca o escanea productos para comenzar.',
                              style: Theme.of(context).textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: cart!.lines.length,
                        itemBuilder: (context, index) {
                          final line = cart.lines[index];
                          return Card(
                            key: Key('cart_line_${line.lineId}'),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          line.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        Text('\$${line.unitPriceClp} c/u'),
                                        if (line.discountClp > 0)
                                          Text(
                                            key: Key(
                                              'cart_line_discount_${line.lineId}',
                                            ),
                                            'Descuento: -\$${line.discountClp}',
                                            style: TextStyle(
                                              color: Colors.green.shade800,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (canApplyPromos)
                                    IconButton(
                                      key: Key(
                                        'cart_line_promo_${line.lineId}',
                                      ),
                                      tooltip: 'Promoción',
                                      onPressed: () =>
                                          _openLinePromo(line.lineId),
                                      icon: const Icon(
                                        Icons.local_offer_outlined,
                                      ),
                                    ),
                                  IconButton(
                                    key: Key(
                                      'cart_line_qty_minus_${line.lineId}',
                                    ),
                                    onPressed: line.quantity > 1
                                        ? () => _updateLineQuantity(
                                            line.lineId,
                                            line.quantity - 1,
                                          )
                                        : null,
                                    icon: const Icon(Icons.remove),
                                  ),
                                  Text(
                                    key: Key(
                                      'cart_line_qty_label_${line.lineId}',
                                    ),
                                    '${line.quantity}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  IconButton(
                                    key: Key(
                                      'cart_line_qty_plus_${line.lineId}',
                                    ),
                                    onPressed: () => _updateLineQuantity(
                                      line.lineId,
                                      line.quantity + 1,
                                    ),
                                    icon: const Icon(Icons.add),
                                  ),
                                  IconButton(
                                    key: Key('cart_line_remove_${line.lineId}'),
                                    tooltip: 'Quitar',
                                    onPressed: () => _removeLine(line.lineId),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        bodyRight: AtriaBorderedPanel(
          child: CheckoutPanel(
            composition: widget.composition,
            cartId: _cartId,
            totalClp: totalClp,
            enabled: cartHasLines,
            requiresSellerCode: requiresSellerCode,
            allowsInvoiceCheckout: allowsInvoiceCheckout,
            allowsCardPayments: allowsCardPayments,
            allowsTransbankTerminal: allowsTransbankTerminal,
            onSuccess: _onCheckoutSuccess,
          ),
        ),
      ),
    );
  }
}
