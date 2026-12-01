import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/di/pos_composition.dart';

import 'pump_test_helpers.dart';

Future<void> enterLoginViaUi(
  WidgetTester tester, {
  String username = 'usr_cajero',
  String pin = PosComposition.demoPin,
}) async {
  await tester.enterText(
    find.byKey(const Key('login_user_id_field')),
    username,
  );
  await tester.enterText(
    find.byKey(const Key('login_pin_field')),
    pin,
  );
  await tester.tap(find.byKey(const Key('login_button')));
  await settleIgnoringClock(tester);
}