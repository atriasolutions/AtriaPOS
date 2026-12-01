const FORMATS = [
  'ean_13',
  'ean_8',
  'upc_a',
  'upc_e',
  'code_128',
  'qr_code',
];

const MAX_EDGE = 1600;

function loadImageFromFile(file) {
  return new Promise((resolve, reject) => {
    const url = URL.createObjectURL(file);
    const img = new Image();
    img.onload = () => {
      URL.revokeObjectURL(url);
      resolve(img);
    };
    img.onerror = () => {
      URL.revokeObjectURL(url);
      reject(new Error('No se pudo leer la imagen'));
    };
    img.src = url;
  });
}

function imageToCanvas(img) {
  let { width, height } = img;
  const max = Math.max(width, height);
  if (max > MAX_EDGE) {
    const scale = MAX_EDGE / max;
    width = Math.round(width * scale);
    height = Math.round(height * scale);
  }
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d', { willReadFrequently: true });
  ctx.drawImage(img, 0, 0, width, height);
  return { canvas, ctx };
}

async function decodeWithBarcodeDetector(canvas) {
  if (!('BarcodeDetector' in globalThis)) return [];
  const detector = new BarcodeDetector({ formats: FORMATS });
  const codes = await detector.detect(canvas);
  return codes
    .map((c) => (c.rawValue || '').trim())
  .filter((c) => c.length > 0);
}

let zxingReady = false;

async function ensureZxing() {
  if (zxingReady) return;
  const mod = await import('../vendor/zxing-wasm/es/reader/index.js');
  await mod.prepareZXingModule({
    overrides: {
      locateFile: (path) =>
        new URL(`../vendor/zxing-wasm/reader/${path}`, import.meta.url).href,
    },
    fireImmediately: true,
  });
  zxingReady = true;
  return mod;
}

async function decodeWithZxing(canvas) {
  try {
    const mod = await ensureZxing();
    const imageData = canvas
      .getContext('2d')
      .getImageData(0, 0, canvas.width, canvas.height);
    const results = await mod.readBarcodes(imageData, {
      tryHarder: true,
      formats: [],
    });
    return results
      .map((r) => (r.text || '').trim())
      .filter((c) => c.length > 0);
  } catch {
    return [];
  }
}

export async function decodeBarcodesFromFile(file) {
  const img = await loadImageFromFile(file);
  const { canvas } = imageToCanvas(img);
  const fromApi = await decodeWithBarcodeDetector(canvas);
  if (fromApi.length > 0) return [...new Set(fromApi)];
  const fromZxing = await decodeWithZxing(canvas);
  return [...new Set(fromZxing)];
}