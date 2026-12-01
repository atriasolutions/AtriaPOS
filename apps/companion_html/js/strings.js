export const modeLabel = (mode) => {
  switch ((mode || '').toUpperCase()) {
    case 'VENDER':
      return 'Vender';
    case 'RECEIPT_SCAN':
      return 'Ingreso mercadería';
    case 'COUNT_SCAN':
      return 'Conteo inventario';
    default:
      return mode || '';
  }
};

export const statusConnecting = 'Conectando con la caja…';
export const statusConnected = 'En la caja — listo para escanear';
export const statusFailed = 'No se pudo conectar';
export const decodeReading = 'Leyendo…';
export const decodeNone = 'No se leyó el código. Pruebe de nuevo o escríbalo.';
export const decodeMulti = 'Varios códigos: toque el correcto.';
export const sentPrefix = 'Enviado:';
export const linkRejected = 'Ese código ya no sirve. Pida uno nuevo en la caja.';