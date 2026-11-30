import 'package:core/api/api.dart';
import 'package:core/domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/audit_trail_screen.dart';
import 'package:pos_app/screens/store_config_screen.dart';

import 'wide_viewport.dart';

void main() {
  testWidgets('SC-188-UI-01 dueño aplica preset y auditoría CONFIG', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await composition.ensureDemoStore();
    await composition.ensureDemoUsers();
    await composition.authService.login(
      kDemoStoreId,
      const LoginRequest(username: 'usr_dueno', pin: PosComposition.demoPin),
    );

    await tester.pumpWidget(
      MaterialApp(home: StoreConfigScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('store_config_presets_section')), findsOneWidget);
    await tester.tap(find.byKey(const Key('store_config_preset_retail_alimentos')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('store_config_preset_confirm_dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('store_config_preset_apply')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('store_config_preset_applied_snackbar')), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: AuditTrailScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('audit_trail_cat_ventas')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('audit_trail_cat_inventario')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('audit_trail_cat_usuarios')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('audit_trail_cat_config')));
    await tester.tap(find.byKey(const Key('audit_trail_cat_config')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('audit_trail_apply_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Preset retail_alimentos'), findsOneWidget);
  });
}