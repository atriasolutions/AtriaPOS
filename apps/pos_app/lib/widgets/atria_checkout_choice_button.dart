import 'package:flutter/material.dart';

import '../theme/atria_touch_targets.dart';

/// Altura del badge circular del icono en botones de elección.
const double kCheckoutChoiceIconSlotHeight = 38;

class _CheckoutChoiceStyle {
  const _CheckoutChoiceStyle({
    required this.background,
    required this.foreground,
    required this.side,
    required this.iconAccent,
  });

  final Color background;
  final Color foreground;
  final BorderSide? side;
  final Color iconAccent;

  static _CheckoutChoiceStyle resolve({
    required ColorScheme cs,
    required bool selected,
    Color? accent,
  }) {
    final iconAccent = accent ?? cs.primary;
    if (selected) {
      return _CheckoutChoiceStyle(
        background: cs.primary,
        foreground: cs.onPrimary,
        side: null,
        iconAccent: cs.primary,
      );
    }
    return _CheckoutChoiceStyle(
      background: cs.surfaceContainerHigh,
      foreground: cs.onSurface,
      side: BorderSide(color: cs.outlineVariant),
      iconAccent: iconAccent,
    );
  }
}

class AtriaCheckoutChoiceOption<T> {
  const AtriaCheckoutChoiceOption({
    required this.value,
    required this.label,
    this.key,
    this.icon,
    this.iconAccentColor,
    this.neutralUnselectedIcon = false,
  });

  final T value;
  final String label;
  final Key? key;
  final IconData? icon;
  final Color? iconAccentColor;
  final bool neutralUnselectedIcon;
}

class AtriaCheckoutChoiceRow<T> extends StatelessWidget {
  const AtriaCheckoutChoiceRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.enabled = true,
  });

  final List<AtriaCheckoutChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T>? onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final option in options)
          AtriaCheckoutChoiceButton(
            buttonKey: option.key,
            label: option.label,
            selected: option.value == selected,
            enabled: enabled,
            icon: option.icon,
            iconAccentColor: option.iconAccentColor,
            neutralUnselectedIcon: option.neutralUnselectedIcon,
            onPressed: enabled && onSelected != null
                ? () => onSelected!(option.value)
                : null,
          ),
      ],
    );
  }
}

class AtriaCheckoutChoiceButton extends StatelessWidget {
  const AtriaCheckoutChoiceButton({
    super.key,
    this.buttonKey,
    required this.label,
    required this.selected,
    this.enabled = true,
    this.onPressed,
    this.icon,
    this.iconAccentColor,
    this.neutralUnselectedIcon = false,
  });

  final Key? buttonKey;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? iconAccentColor;
  final bool neutralUnselectedIcon;

  /// Claro: índigo del esquema (no negro). Oscuro: onSurface, sin cambio.
  static Color _neutralIconColor(ColorScheme cs) {
    if (cs.brightness == Brightness.dark) return cs.onSurface;
    return cs.onPrimaryContainer;
  }

  Widget _buildIconBadge(
    ColorScheme cs,
    _CheckoutChoiceStyle style, {
    required bool interactive,
  }) {
    if (icon == null) {
      return const SizedBox(height: kCheckoutChoiceIconSlotHeight);
    }
    // Carrito vacío: botón disabled (fondo gris). No usar onPrimary o el icono desaparece.
    final useNeutral = (!selected && neutralUnselectedIcon) ||
        (selected && !interactive);
    final neutralIcon = _neutralIconColor(cs);
    final iconColor = selected && interactive
        ? cs.onPrimary
        : useNeutral
            ? neutralIcon
            : style.iconAccent;
    final circleColor = selected && interactive
        ? cs.onPrimary.withValues(alpha: 0.2)
        : useNeutral
            ? neutralIcon.withValues(alpha: 0.15)
            : style.iconAccent.withValues(alpha: 0.15);

    return SizedBox(
      height: kCheckoutChoiceIconSlotHeight,
      width: kCheckoutChoiceIconSlotHeight,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 26, color: iconColor),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = _CheckoutChoiceStyle.resolve(
      cs: cs,
      selected: selected,
      accent: iconAccentColor,
    );
    final canPress = enabled && onPressed != null;
    final textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          key: buttonKey,
          onPressed: canPress ? onPressed : null,
          style: atriaFilledButtonStyle(
            cs: cs,
            background: style.background,
            foreground: style.foreground,
            side: style.side,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildIconBadge(cs, style, interactive: canPress),
              const SizedBox(height: 4),
              Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: canPress
                      ? style.foreground
                      : cs.onSurface.withValues(alpha: 0.74),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}