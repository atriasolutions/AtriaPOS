enum BoletaDeliveryChannel {
  correo('CORREO'),
  whatsapp('WHATSAPP');

  const BoletaDeliveryChannel(this.apiValue);

  final String apiValue;

  static BoletaDeliveryChannel? tryFromApi(String raw) {
    final upper = raw.trim().toUpperCase();
    for (final c in BoletaDeliveryChannel.values) {
      if (c.apiValue == upper) return c;
    }
    return null;
  }

  static BoletaDeliveryChannel fromApi(String raw) {
    return tryFromApi(raw) ?? BoletaDeliveryChannel.correo;
  }
}