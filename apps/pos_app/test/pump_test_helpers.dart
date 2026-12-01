import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// El reloj de [PosStatusStrip] evita `pumpAndSettle` sin límite.
Future<void> pumpPosShell(WidgetTester tester, {Duration? elapsed}) async {
  await tester.pump();
  await tester.pump(elapsed ?? const Duration(milliseconds: 300));
}

Future<void> settleIgnoringClock(
  WidgetTester tester, {
  Duration timeout = const Duration(seconds: 2),
}) async {
  await tester.pumpAndSettle(timeout);
}

Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 80,
  Duration step = const Duration(milliseconds: 50),
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(step);
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('No apareció ${finder.description} tras ${maxPumps * step.inMilliseconds} ms');
}

Future<void> pumpUntilLoginReady(WidgetTester tester) async {
  await pumpUntilFound(tester, find.byKey(const Key('login_user_id_field')));
}