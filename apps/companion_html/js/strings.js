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
export const captureTips =
  'Buena luz, código centrado y sin reflejos. Acérquese antes de fotografiar.';
export const decodeReading = 'Leyendo código en la foto…';
export const decodeNone = 'No se leyó el código en esta foto.';
export const decodeMulti = 'Varios códigos: toque el correcto y luego envíe.';
export const detectedPrefix = 'Código detectado:';
export const sendToPos = 'Enviar a la caja';
export const retryPhoto = 'Otra foto';
export const sentPrefix = 'Enviado:';
export const linkRejected = 'Ese código ya no sirve. Pida uno nuevo en la caja.';