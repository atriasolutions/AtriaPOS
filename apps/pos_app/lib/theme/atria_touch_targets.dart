import 'package:flutter/material.dart';

/// Altura mínima de controles táctiles en operación (mostrador).
/// Referencia visual: botones Efectivo/Débito/Crédito en checkout.
const double kMinTouchHeight = 56;

/// Acciones compactas en AppBar (Stock, etc.).
const double kAppBarActionButtonHeight = 44;

EdgeInsets touchPadding({double horizontal = 16, double vertical = 12}) {
  return EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);
}

ButtonStyle touchPrimaryButtonStyle(ThemeData theme) {
  return FilledButton.styleFrom(
    minimumSize: const Size(0, kMinTouchHeight),
    padding: touchPadding(horizontal: 20),
  );
}

/// FilledButton con fondos explícitos (M3 no aplica `styleFrom` si queda surfaceTint).
ButtonStyle atriaFilledButtonStyle({
  required ColorScheme cs,
  required Color background,
  required Color foreground,
  BorderSide? side,
  EdgeInsetsGeometry padding =
      const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
}) {
  return ButtonStyle(
    minimumSize: WidgetStateProperty.all(const Size(0, kMinTouchHeight)),
    padding: WidgetStateProperty.all(padding),
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return cs.surfaceContainerHighest;
      }
      return background;
    }),
    foregroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return cs.onSurface.withValues(alpha: 0.38);
      }
      return foreground;
    }),
    side: WidgetStateProperty.all(side ?? BorderSide.none),
    elevation: WidgetStateProperty.all(0),
    surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
    shadowColor: WidgetStateProperty.all(Colors.transparent),
  );
}

/// OutlinedButton con fondo y contorno explícitos (M3).
ButtonStyle atriaOutlinedButtonStyle({
  required ColorScheme cs,
  Color? foreground,
  Color? background,
  BorderSide? side,
  EdgeInsetsGeometry padding =
      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
}) {
  final fg = foreground ?? cs.primary;
  final bg = background ?? cs.surfaceContainerHigh;
  final border = side ?? BorderSide(color: cs.primary);

  return ButtonStyle(
    minimumSize: WidgetStateProperty.all(
      const Size(0, kAppBarActionButtonHeight),
    ),
    padding: WidgetStateProperty.all(padding),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: VisualDensity.compact,
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return cs.surfaceContainerHighest;
      }
      return bg;
    }),
    foregroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return cs.onSurface.withValues(alpha: 0.38);
      }
      return fg;
    }),
    side: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return BorderSide(color: cs.outlineVariant);
      }
      return border;
    }),
    elevation: WidgetStateProperty.all(0),
    surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
    shadowColor: WidgetStateProperty.all(Colors.transparent),
  );
}

InputDecoration touchTextFieldDecoration({
  required String labelText,
  String? hintText,
}) {
  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: const OutlineInputBorder(),
    isDense: false,
  );
}