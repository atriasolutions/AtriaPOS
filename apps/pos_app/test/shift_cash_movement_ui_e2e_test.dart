import 'package:core/api/api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/config/store_config.dart';
import 'package:pos_app/di/pos_composition.dart';
import 'package:pos_app/screens/sale_screen.dart';
import 'package:pos_app/screens/shift_cash_movement_screen.dart';

import 'options_navigation_helpers.dart';
import 'wide_viewport.dart';

Future<void> _loginSupervisorOpenShift(PosComposition composition) async {
  await composition.ensureDemoStore();
  await composition.ensureDemoUsers();
  await composition.authService.login(
    kDemoStoreId,
    const LoginRequest(username: 'usr_supervisor', pin: PosComposition.demoPin),
  );
  await composition.shiftService.openShift(
    kDemoStoreId,
    const OpenShiftRequest(openingCashClp: 10000),
  );
}

Future<void> _pumpMovementScreen(WidgetTester tester, PosComposition composition) async {
  await tester.pumpWidget(
    MaterialApp(home: ShiftCashMovementScreen(composition: composition)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('SC-173-UI-01 registra ingreso', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await _loginSupervisorOpenShift(composition);
    await _pumpMovementScreen(tester, composition);

    await tester.enterText(
      find.byKey(const Key('shift_cash_amount_field')),
      '5000',
    );
    await tester.tap(find.byKey(const Key('shift_cash_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shift_cash_success_snackbar')), findsOneWidget);
    expect(find.byKey(const Key('shift_cash_movement_list')), findsOneWidget);
  });

  testWidgets('SC-173-UI-02 registra retiro', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await _loginSupervisorOpenShift(composition);
    await _pumpMovementScreen(tester, composition);

    await tester.tap(find.text('Retiro'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('shift_cash_amount_field')),
      '3000',
    );
    await tester.tap(find.byKey(const Key('shift_cash_submit_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('RETIRO'), findsWidgets);
    expect(find.textContaining('3000'), findsWidgets);
  });

  testWidgets('SC-173-UI-03 retiro excesivo muestra error', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await _loginSupervisorOpenShift(composition);
    await _pumpMovementScreen(tester, composition);

    await tester.tap(find.text('Retiro'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('shift_cash_amount_field')),
      '50000',
    );
    await tester.tap(find.byKey(const Key('shift_cash_submit_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('shift_cash_success_snackbar')), findsNothing);
    expect(find.textContaining('negativo'), findsOneWidget);
  });

  testWidgets('SC-173-UI-04 navega desde Opciones', (tester) async {
    setWideSaleViewport(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final composition = PosComposition.memory();
    addTearDown(composition.close);
    await _loginSupervisorOpenShift(composition);

    await tester.pumpWidget(
      MaterialApp(home: SaleScreen(composition: composition)),
    );
    await tester.pumpAndSettle();

    await tapOptionsMenuItem(tester, const Key('operation_menu_shift_cash'));
    expect(find.byKey(const Key('shift_cash_amount_field')), findsOneWidget);
    expect(find.byKey(const Key('shift_cash_submit_button')), findsOneWidget);
  });
}