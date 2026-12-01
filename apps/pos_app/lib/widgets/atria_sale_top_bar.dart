import 'package:core/application/ports/trusted_clock.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';
import '../menu/pos_menu_ui.dart';
import '../theme/atria_touch_targets.dart';
import 'atria_appearance_icon_button.dart';
import 'pos_clock_display.dart';
import 'sale_operation_menu.dart';

const double _kSaleChromeIconSize = 26;
const double _kSaleBarProductButtonHeight = 44;

/// Padding horizontal de página Vender (barra y cuerpo).
const double kSalePagePadding = 16;

/// Hueco entre columna catálogo y columna pago.
const double kSaleColumnGap = 16;

/// Catálogo y pago en el mismo grid que la barra: un solo par de Expanded.
class SaleWorkspaceLayout extends StatelessWidget {
  const SaleWorkspaceLayout({
    super.key,
    required this.barLeft,
    required this.barRight,
    required this.bodyLeft,
    required this.bodyRight,
  });

  final Widget barLeft;
  final Widget barRight;
  final Widget bodyLeft;
  final Widget bodyRight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: SizedBox(
            height: kMinTouchHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: kSalePagePadding),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: barLeft),
                  const SizedBox(width: kSaleColumnGap),
                  Expanded(child: barRight),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              kSalePagePadding,
              0,
              kSalePagePadding,
              kSalePagePadding,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: bodyLeft),
                const SizedBox(width: kSaleColumnGap),
                Expanded(child: bodyRight),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class AtriaSaleCommandBar extends StatelessWidget {
  const AtriaSaleCommandBar({
    super.key,
    required this.composition,
    required this.clock,
    required this.visibleEntries,
    this.showProductStock = false,
    this.onOpenProducts,
    this.onChangeSession,
    this.onMenuReturned,
    this.scannerAction,
    this.onCompanionQr,
    this.lowStockAlertCount = 0,
    this.onLowStockAlerts,
  });

  final PosComposition composition;
  final TrustedClock clock;
  final List<PosMenuEntry> visibleEntries;
  final bool showProductStock;
  final VoidCallback? onOpenProducts;
  final VoidCallback? onChangeSession;
  final VoidCallback? onMenuReturned;
  final Widget? scannerAction;
  final VoidCallback? onCompanionQr;
  final int lowStockAlertCount;
  final VoidCallback? onLowStockAlerts;

  Widget? _buildProductsButton(BuildContext context) {
    if (!showProductStock || onOpenProducts == null) return null;
    final scheme = Theme.of(context).colorScheme;
    return FilledButton.icon(
      key: const Key('sale_top_products'),
      onPressed: onOpenProducts,
      style:
          atriaFilledButtonStyle(
            cs: scheme,
            background: scheme.secondary,
            foreground: scheme.onSecondary,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ).copyWith(
            minimumSize: WidgetStateProperty.all(
              const Size(0, _kSaleBarProductButtonHeight),
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
      icon: const Icon(Icons.inventory_2_outlined, size: 20),
      label: const Text('PRODUCTOS'),
    );
  }

  /// Opciones + PRODUCTOS: mismo Expanded que el panel catálogo.
  Widget leadingSlot(BuildContext context) {
    final showOptions =
        optionsMenuEntries(visibleEntries).isNotEmpty ||
        onChangeSession != null;
    final showAlerts = lowStockAlertCount > 0 && onLowStockAlerts != null;
    final productsButton = _buildProductsButton(context);

    final menu = SaleOperationMenu(
      composition: composition,
      visibleEntries: visibleEntries,
      onChangeSession: onChangeSession,
      onNavigated: onMenuReturned,
      menuAnchor: Builder(
        builder: (context) {
          final cs = Theme.of(context).colorScheme;
          return Material(
            color: cs.primary,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.apps, size: 18, color: cs.onPrimary),
                  const SizedBox(width: 6),
                  Text('Opciones', style: TextStyle(color: cs.onPrimary)),
                ],
              ),
            ),
          );
        },
      ),
    );

    final leading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showAlerts) ...[
          IconButton(
            key: const Key('sale_low_stock_alerts_button'),
            tooltip: 'Stock bajo',
            iconSize: _kSaleChromeIconSize,
            onPressed: onLowStockAlerts,
            icon: Badge(
              key: const Key('sale_low_stock_alerts_badge'),
              label: Text('$lowStockAlertCount'),
              child: const Icon(Icons.warning_amber_rounded),
            ),
          ),
        ],
        if (showOptions && showAlerts) const SizedBox(width: 4),
        if (showOptions) menu,
        if (showOptions && scannerAction != null) const SizedBox(width: 8),
        if (scannerAction != null) scannerAction!,
      ],
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: leading,
          ),
        ),
        if (productsButton != null)
          Align(
            alignment: Alignment.centerRight,
            child: productsButton,
          ),
      ],
    );
  }

  /// Apariencia, QR y reloj: mismo Expanded que el panel de pago.
  Widget trailingSlot(BuildContext context) {
    final debugTrailingInset = kDebugMode ? 56.0 : 0.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Padding(
          padding: EdgeInsets.only(right: debugTrailingInset),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AtriaAppearanceIconButton(
                buttonKey: const Key('sale_appearance_button'),
                iconSize: _kSaleChromeIconSize,
              ),
              if (onCompanionQr != null)
                IconButton(
                  key: const Key('companion_qr_vender_button'),
                  tooltip: 'Escáner celular (Wi‑Fi)',
                  iconSize: _kSaleChromeIconSize,
                  onPressed: onCompanionQr,
                  icon: const Icon(Icons.qr_code),
                ),
              const SizedBox(width: 4),
              PosClockDisplay(clock: clock),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SaleWorkspaceLayout(
      barLeft: leadingSlot(context),
      barRight: trailingSlot(context),
      bodyLeft: const SizedBox.expand(),
      bodyRight: const SizedBox.expand(),
    );
  }
}

/// Alias temporal para imports existentes.
typedef AtriaSaleTopBar = AtriaSaleCommandBar;
