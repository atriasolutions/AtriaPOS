import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/theme/atria_theme.dart';
import 'package:pos_app/widgets/atria_checkout_choice_button.dart';

Widget _wrap(Widget child, {required Brightness brightness}) {
  final theme = brightness == Brightness.light ? AtriaTheme.light : AtriaTheme.dark;
  return MaterialApp(
    theme: theme,
    home: Scaffold(
      body: SizedBox(
        width: 400,
        child: Row(children: [child]),
      ),
    ),
  );
}

void main() {
  testWidgets('opción no seleccionada usa onSurface legible', (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        _wrap(
          const AtriaCheckoutChoiceButton(
            label: 'Boleta',
            selected: false,
            icon: Icons.receipt_long_outlined,
            onPressed: _noop,
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();

      final cs = Theme.of(tester.element(find.text('Boleta'))).colorScheme;
      final labelStyle = DefaultTextStyle.of(tester.element(find.text('Boleta'))).style;
      expect(labelStyle.color, cs.onSurface);

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      final bg = button.style?.backgroundColor?.resolve({});
      expect(bg, cs.surfaceContainerHigh);
    }
  });

  testWidgets('seleccionado aplica fondo primary (M3 sin surfaceTint)', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AtriaCheckoutChoiceButton(
          label: 'Boleta',
          selected: true,
          icon: Icons.receipt_long_outlined,
          onPressed: _noop,
        ),
        brightness: Brightness.light,
      ),
    );
    await tester.pumpAndSettle();

    final cs = Theme.of(tester.element(find.text('Boleta'))).colorScheme;
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    final bg = button.style?.backgroundColor?.resolve(const <WidgetState>{});
    expect(bg, cs.primary);

    final icon = tester.widget<Icon>(find.byIcon(Icons.receipt_long_outlined));
    expect(icon.color, cs.onPrimary);
  });

  testWidgets('seleccionado deshabilitado no usa onPrimary sobre fondo gris',
      (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        _wrap(
          const AtriaCheckoutChoiceButton(
            label: 'Boleta',
            selected: true,
            enabled: false,
            icon: Icons.receipt_long_outlined,
            neutralUnselectedIcon: true,
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();

      final cs = Theme.of(tester.element(find.text('Boleta'))).colorScheme;
      final icon = tester.widget<Icon>(find.byIcon(Icons.receipt_long_outlined));
      final expected = brightness == Brightness.dark
          ? cs.onSurface
          : cs.onPrimaryContainer;
      expect(icon.color, expected);
      expect(icon.color, isNot(cs.onPrimary));
    }
  });

  testWidgets('neutralUnselectedIcon: índigo en claro, onSurface en oscuro',
      (tester) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        _wrap(
          const AtriaCheckoutChoiceButton(
            label: 'Un medio',
            selected: false,
            icon: Icons.payments_outlined,
            neutralUnselectedIcon: true,
            onPressed: _noop,
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();

      final cs = Theme.of(tester.element(find.text('Un medio'))).colorScheme;
      final icon = tester.widget<Icon>(find.byIcon(Icons.payments_outlined));
      if (brightness == Brightness.dark) {
        expect(icon.color, cs.onSurface);
      } else {
        expect(icon.color, cs.onPrimaryContainer);
        expect(icon.color, isNot(cs.onSurface));
      }
    }
  });
}

void _noop() {}