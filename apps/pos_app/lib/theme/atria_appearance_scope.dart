import 'package:flutter/material.dart';

import 'atria_appearance_controller.dart';

class AtriaAppearanceScope extends InheritedNotifier<AtriaAppearanceController> {
  const AtriaAppearanceScope({
    super.key,
    required AtriaAppearanceController controller,
    required super.child,
  }) : super(notifier: controller);

  static AtriaAppearanceScope? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AtriaAppearanceScope>();
  }
}