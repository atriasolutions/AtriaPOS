enum DteStatus {
  emitida('EMITIDA'),
  pendienteDte('PENDIENTE_DTE'),
  rechazadaSii('RECHAZADA_SII');

  const DteStatus(this.apiValue);

  final String apiValue;

  static DteStatus fromApi(String value) {
    return DteStatus.values.firstWhere(
      (s) => s.apiValue == value.trim().toUpperCase(),
      orElse: () => DteStatus.pendienteDte,
    );
  }

  /// Etiqueta UI plantilla Atria POS.
  String get displayLabelAtriaPos => switch (this) {
        DteStatus.emitida => 'Emitida',
        DteStatus.pendienteDte => 'Pendiente de envío al SII',
        DteStatus.rechazadaSii => 'Rechazada por el SII',
      };

  static String displayLabelForApi(String value) {
    return fromApi(value).displayLabelAtriaPos;
  }
}