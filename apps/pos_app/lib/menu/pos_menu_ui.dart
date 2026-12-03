import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';

import '../di/pos_composition.dart';
import '../screens/audit_trail_screen.dart';
import '../screens/certificate_status_screen.dart';
import '../screens/close_shift_screen.dart';
import '../screens/shift_cash_movement_screen.dart';
import '../screens/daily_sales_screen.dart';
import '../screens/sales_export_screen.dart';
import '../screens/dte_queue_screen.dart';
import '../screens/inventory_close_screen.dart';
import '../screens/product_create_screen.dart';
import '../screens/product_exchange_screen.dart';
import '../screens/shift_sales_screen.dart';
import '../screens/stock_adjust_screen.dart';
import '../screens/stock_insights_screen.dart';
import '../screens/restock_suggestions_screen.dart';
import '../screens/product_margins_screen.dart';
import '../screens/stock_receipt_screen.dart';
import '../screens/options_screen.dart';
import '../screens/pos_data_backup_screen.dart';
import '../screens/store_config_screen.dart';
import '../screens/user_list_screen.dart';

enum PosMenuCategory { ventas, fiscal, inventario, administracion }

const _categoryDisplayOrder = <PosMenuCategory>[
  PosMenuCategory.ventas,
  PosMenuCategory.fiscal,
  PosMenuCategory.inventario,
  PosMenuCategory.administracion,
];

PosMenuCategory categoryFor(PosMenuEntry entry) {
  return switch (entry) {
    PosMenuEntry.shiftSales ||
    PosMenuEntry.productExchange ||
    PosMenuEntry.closeShift ||
    PosMenuEntry.shiftCashMovement ||
    PosMenuEntry.dailySales ||
    PosMenuEntry.salesExport =>
      PosMenuCategory.ventas,
    PosMenuEntry.dteQueue ||
    PosMenuEntry.fiscalCertificate ||
    PosMenuEntry.auditTrail =>
      PosMenuCategory.fiscal,
    PosMenuEntry.stockAdjust ||
    PosMenuEntry.stockReceipt ||
    PosMenuEntry.inventoryClose ||
    PosMenuEntry.stockInsights ||
    PosMenuEntry.restockSuggestions ||
    PosMenuEntry.productMargins =>
      PosMenuCategory.inventario,
  PosMenuEntry.userManagement ||
    PosMenuEntry.storeConfig ||
    PosMenuEntry.posDataBackup =>
      PosMenuCategory.administracion,
    PosMenuEntry.productCreate => PosMenuCategory.inventario,
  };
}

String categoryTitle(PosMenuCategory category) {
  return switch (category) {
    PosMenuCategory.ventas => 'Ventas y caja',
    PosMenuCategory.fiscal => 'Fiscal',
    PosMenuCategory.inventario => 'Inventario',
    PosMenuCategory.administracion => 'Administración',
  };
}

/// Ítems visibles para pantalla Opciones (sin nuevo producto).
List<PosMenuEntry> optionsMenuEntries(List<PosMenuEntry> visible) {
  return sortMenuEntries(visible)
      .where((e) => e != PosMenuEntry.productCreate)
      .toList();
}

/// Agrupa por categoría; omite secciones vacías.
Map<PosMenuCategory, List<PosMenuEntry>> groupMenuEntries(
  List<PosMenuEntry> visible,
) {
  final grouped = <PosMenuCategory, List<PosMenuEntry>>{};
  for (final entry in optionsMenuEntries(visible)) {
    final cat = categoryFor(entry);
    grouped.putIfAbsent(cat, () => []).add(entry);
  }
  final result = <PosMenuCategory, List<PosMenuEntry>>{};
  for (final cat in _categoryDisplayOrder) {
    final items = grouped[cat];
    if (items != null && items.isNotEmpty) {
      result[cat] = items;
    }
  }
  return result;
}

Future<void> openOptionsScreen(
  BuildContext context,
  PosComposition composition,
  List<PosMenuEntry> visibleEntries, {
  VoidCallback? onChangeSession,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => OptionsScreen(
        composition: composition,
        visibleEntries: visibleEntries,
        onChangeSession: onChangeSession,
      ),
    ),
  );
}

IconData menuIconFor(PosMenuEntry entry) {
  return switch (entry) {
    PosMenuEntry.shiftSales => Icons.receipt_long_outlined,
    PosMenuEntry.productExchange => Icons.swap_horiz,
    PosMenuEntry.closeShift => Icons.point_of_sale,
    PosMenuEntry.shiftCashMovement => Icons.sync_alt,
    PosMenuEntry.dteQueue => Icons.cloud_queue,
    PosMenuEntry.fiscalCertificate => Icons.verified_user_outlined,
    PosMenuEntry.dailySales => Icons.calendar_today,
    PosMenuEntry.salesExport => Icons.file_download_outlined,
    PosMenuEntry.auditTrail => Icons.fact_check_outlined,
    PosMenuEntry.stockAdjust => Icons.tune,
    PosMenuEntry.stockReceipt => Icons.move_to_inbox_outlined,
    PosMenuEntry.inventoryClose => Icons.inventory_2_outlined,
    PosMenuEntry.stockInsights => Icons.insights_outlined,
    PosMenuEntry.restockSuggestions => Icons.playlist_add_check_outlined,
    PosMenuEntry.productMargins => Icons.percent_outlined,
    PosMenuEntry.productCreate => Icons.add_box_outlined,
    PosMenuEntry.userManagement => Icons.people_outline,
    PosMenuEntry.storeConfig => Icons.storefront_outlined,
    PosMenuEntry.posDataBackup => Icons.backup_outlined,
  };
}

/// Orden visual del menú operación (sin duplicar productCreate en popup si va en top bar).
const posMenuDisplayOrder = <PosMenuEntry>[
  PosMenuEntry.shiftSales,
  PosMenuEntry.productExchange,
  PosMenuEntry.closeShift,
  PosMenuEntry.shiftCashMovement,
  PosMenuEntry.dteQueue,
  PosMenuEntry.fiscalCertificate,
  PosMenuEntry.dailySales,
  PosMenuEntry.salesExport,
  PosMenuEntry.auditTrail,
  PosMenuEntry.stockAdjust,
  PosMenuEntry.stockReceipt,
  PosMenuEntry.inventoryClose,
  PosMenuEntry.stockInsights,
  PosMenuEntry.restockSuggestions,
  PosMenuEntry.productMargins,
  PosMenuEntry.productCreate,
  PosMenuEntry.userManagement,
  PosMenuEntry.storeConfig,
  PosMenuEntry.posDataBackup,
];

List<PosMenuEntry> sortMenuEntries(List<PosMenuEntry> visible) {
  final set = visible.toSet();
  return posMenuDisplayOrder.where(set.contains).toList();
}

/// Misma regla que menú Operación → Nuevo producto (SLICE-84).
bool canCreateProduct(UserRole role, PosTemplateId templateId) {
  return PosMenuPolicy.visibleForTemplateId(role, templateId)
      .contains(PosMenuEntry.productCreate);
}

String popupValueFor(PosMenuEntry entry) {
  return switch (entry) {
    PosMenuEntry.shiftSales => 'sales',
    PosMenuEntry.productExchange => 'product_exchange',
    PosMenuEntry.closeShift => 'close',
    PosMenuEntry.shiftCashMovement => 'shift_cash',
    PosMenuEntry.dteQueue => 'dte',
    PosMenuEntry.fiscalCertificate => 'certificate',
    PosMenuEntry.dailySales => 'daily',
    PosMenuEntry.salesExport => 'sales_export',
    PosMenuEntry.auditTrail => 'audit',
    PosMenuEntry.stockAdjust => 'stock',
    PosMenuEntry.stockReceipt => 'stock_receipt',
    PosMenuEntry.inventoryClose => 'inventory_close',
    PosMenuEntry.stockInsights => 'stock_insights',
    PosMenuEntry.restockSuggestions => 'restock_suggestions',
    PosMenuEntry.productMargins => 'product_margins',
    PosMenuEntry.productCreate => 'product',
    PosMenuEntry.userManagement => 'users',
    PosMenuEntry.storeConfig => 'store_config',
    PosMenuEntry.posDataBackup => 'pos_data_backup',
  };
}

String menuLabelFor(PosMenuEntry entry) {
  return switch (entry) {
    PosMenuEntry.shiftSales => 'Ventas del turno',
    PosMenuEntry.productExchange => 'Cambio de producto',
    PosMenuEntry.closeShift => 'Cerrar caja',
    PosMenuEntry.shiftCashMovement => 'Movimientos de caja',
    PosMenuEntry.dteQueue => 'Cola DTE',
    PosMenuEntry.fiscalCertificate => 'Certificado SII',
    PosMenuEntry.dailySales => 'Ventas del día',
    PosMenuEntry.salesExport => 'Exportar ventas CSV',
    PosMenuEntry.auditTrail => 'Auditoría del día',
    PosMenuEntry.stockAdjust => 'Ajuste de stock',
    PosMenuEntry.stockReceipt => 'Ingreso existencias',
    PosMenuEntry.inventoryClose => 'Cierre inventario',
    PosMenuEntry.stockInsights => 'Análisis de stock',
    PosMenuEntry.restockSuggestions => 'Lista de reposición',
    PosMenuEntry.productMargins => 'Margen por producto',
    PosMenuEntry.productCreate => 'Nuevo producto',
    PosMenuEntry.userManagement => 'Usuarios',
    PosMenuEntry.storeConfig => 'Configuración tienda',
    PosMenuEntry.posDataBackup => 'Respaldo de datos',
  };
}

Key menuItemKeyFor(PosMenuEntry entry) {
  return switch (entry) {
    PosMenuEntry.shiftSales => const Key('operation_menu_sales'),
    PosMenuEntry.productExchange =>
      const Key('operation_menu_product_exchange'),
    PosMenuEntry.closeShift => const Key('operation_menu_close'),
    PosMenuEntry.shiftCashMovement => const Key('operation_menu_shift_cash'),
    PosMenuEntry.dteQueue => const Key('operation_menu_dte'),
    PosMenuEntry.fiscalCertificate => const Key('operation_menu_certificate'),
    PosMenuEntry.dailySales => const Key('operation_menu_daily_report'),
    PosMenuEntry.salesExport => const Key('operation_menu_sales_export'),
    PosMenuEntry.auditTrail => const Key('operation_menu_audit'),
    PosMenuEntry.stockAdjust => const Key('operation_menu_stock'),
    PosMenuEntry.stockReceipt => const Key('operation_menu_stock_receipt'),
    PosMenuEntry.inventoryClose => const Key('operation_menu_inventory_close'),
    PosMenuEntry.stockInsights => const Key('operation_menu_stock_insights'),
    PosMenuEntry.restockSuggestions =>
      const Key('operation_menu_restock_suggestions'),
    PosMenuEntry.productMargins =>
      const Key('operation_menu_product_margins'),
    PosMenuEntry.productCreate => const Key('operation_menu_product'),
    PosMenuEntry.userManagement => const Key('operation_menu_users'),
    PosMenuEntry.storeConfig => const Key('operation_menu_store_config'),
    PosMenuEntry.posDataBackup => const Key('operation_menu_pos_backup'),
  };
}

Future<void> navigateForMenuEntry(
  BuildContext context,
  PosComposition composition,
  PosMenuEntry entry,
) async {
  final screen = switch (entry) {
    PosMenuEntry.shiftSales => ShiftSalesScreen(composition: composition),
    PosMenuEntry.productExchange =>
      ProductExchangeScreen(composition: composition),
    PosMenuEntry.closeShift => CloseShiftScreen(composition: composition),
    PosMenuEntry.shiftCashMovement =>
      ShiftCashMovementScreen(composition: composition),
    PosMenuEntry.dteQueue => DteQueueScreen(composition: composition),
    PosMenuEntry.fiscalCertificate =>
      CertificateStatusScreen(composition: composition),
    PosMenuEntry.dailySales => DailySalesScreen(composition: composition),
    PosMenuEntry.salesExport => SalesExportScreen(composition: composition),
    PosMenuEntry.auditTrail => AuditTrailScreen(composition: composition),
    PosMenuEntry.stockAdjust => StockAdjustScreen(composition: composition),
    PosMenuEntry.stockReceipt => StockReceiptScreen(composition: composition),
    PosMenuEntry.inventoryClose =>
      InventoryCloseScreen(composition: composition),
    PosMenuEntry.stockInsights => StockInsightsScreen(composition: composition),
    PosMenuEntry.restockSuggestions =>
      RestockSuggestionsScreen(composition: composition),
    PosMenuEntry.productMargins =>
      ProductMarginsScreen(composition: composition),
    PosMenuEntry.productCreate => ProductCreateScreen(composition: composition),
    PosMenuEntry.userManagement => UserListScreen(composition: composition),
    PosMenuEntry.storeConfig => StoreConfigScreen(composition: composition),
    PosMenuEntry.posDataBackup =>
      PosDataBackupScreen(composition: composition),
  };
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => screen),
  );
}

PopupMenuItem<String> buildPopupMenuItem(PosMenuEntry entry) {
  return PopupMenuItem<String>(
    value: popupValueFor(entry),
    child: Text(
      menuLabelFor(entry),
      key: menuItemKeyFor(entry),
    ),
  );
}