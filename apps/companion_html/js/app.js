import { CompanionSession, parseLaunchParams, parseShortLinkUrl } from './pair.js';
import { decodeBarcodesFromFile } from './decode.js';
import {
  modeLabel,
  statusConnecting,
  statusConnected,
  statusFailed,
  decodeReading,
  decodeNone,
  decodeMulti,
  detectedPrefix,
  sendToPos,
  retryPhoto,
  sentPrefix,
} from './strings.js';

const els = {
  status: document.getElementById('companion_status_label'),
  mode: document.getElementById('companion_mode_label'),
  error: document.getElementById('companion_error_label'),
  pairActions: document.getElementById('pair_actions'),
  pairBtn: document.getElementById('companion_pair_button'),
  scanSection: document.getElementById('scan_section'),
  photoInput: document.getElementById('photo_input'),
  photoBtn: document.getElementById('photo_button'),
  photoResult: document.getElementById('photo_result_section'),
  photoPreview: document.getElementById('photo_preview'),
  decodeStatus: document.getElementById('decode_status'),
  detectedCode: document.getElementById('detected_code'),
  multiPick: document.getElementById('multi_pick'),
  sendDetected: document.getElementById('send_detected_button'),
  retryPhoto: document.getElementById('retry_photo_button'),
  lastAck: document.getElementById('last_ack'),
  manualCode: document.getElementById('manual_code'),
  manualSend: document.getElementById('manual_send'),
  leaveBox: document.getElementById('leave_box'),
  connectFallback: document.getElementById('connect_fallback'),
  pasteLink: document.getElementById('paste_link'),
  useLink: document.getElementById('use_link'),
};

let session = new CompanionSession();
let launchParams = null;
let previewObjectUrl = null;
let pendingCode = null;

function revokePreviewUrl() {
  if (previewObjectUrl) {
    URL.revokeObjectURL(previewObjectUrl);
    previewObjectUrl = null;
  }
}

function clearPhotoFlow() {
  pendingCode = null;
  els.photoPreview.src = '';
  els.photoPreview.classList.add('hidden');
  els.photoResult.classList.add('hidden');
  els.decodeStatus.textContent = '';
  els.detectedCode.classList.add('hidden');
  els.detectedCode.textContent = '';
  els.multiPick.classList.add('hidden');
  els.multiPick.replaceChildren();
  els.sendDetected.classList.add('hidden');
  els.retryPhoto.classList.add('hidden');
  revokePreviewUrl();
}

function showConfirmForCode(code) {
  pendingCode = code.trim();
  els.detectedCode.textContent = `${detectedPrefix} ${pendingCode}`;
  els.detectedCode.classList.remove('hidden');
  els.decodeStatus.classList.add('hidden');
  els.multiPick.classList.add('hidden');
  els.sendDetected.textContent = sendToPos;
  els.sendDetected.classList.remove('hidden');
  els.retryPhoto.textContent = retryPhoto;
  els.retryPhoto.classList.remove('hidden');
}

function hideAll() {
  els.pairActions.classList.add('hidden');
  els.scanSection.classList.add('hidden');
  els.connectFallback.classList.add('hidden');
  els.error.classList.add('hidden');
  els.mode.classList.add('hidden');
}

function showConnected() {
  hideAll();
  clearPhotoFlow();
  els.status.textContent = statusConnected;
  els.mode.textContent = `Modo: ${modeLabel(launchParams.mode)}`;
  els.mode.classList.remove('hidden');
  els.scanSection.classList.remove('hidden');
}

function showFailed(message) {
  hideAll();
  els.status.textContent = statusFailed;
  els.error.textContent = message || '';
  els.error.classList.remove('hidden');
  els.pairActions.classList.remove('hidden');
}

async function resolveShortLink(link) {
  const res = await fetch(link.posBase + '/c/' + encodeURIComponent(link.pairingCode), {
    redirect: 'manual',
  });
  if (res.status !== 302 && res.status !== 301) {
    throw new Error('Enlace inválido');
  }
  const loc = res.headers.get('Location');
  if (!loc) throw new Error('Sin redirect');
  const u = new URL(loc, link.posBase);
  const p = parseLaunchParams(u);
  if (!p) throw new Error('Faltan parámetros');
  return p;
}

async function connect() {
  if (!launchParams) return;
  hideAll();
  els.status.textContent = statusConnecting;
  try {
    session.dispose();
    session = new CompanionSession();
    session.onMessage = onWsMessage;
    await session.pair(launchParams);
    showConnected();
  } catch (e) {
    showFailed(String(e.message || e));
  }
}

function onWsMessage(raw) {
  let msg;
  try {
    msg = JSON.parse(raw);
  } catch {
    return;
  }
  if (msg.type === 'scan' && msg.accepted === true) {
    const name = (msg.productName || '').trim();
    const code = (msg.code || '').trim();
    const line = name
      ? `${sentPrefix} ${code} — ${name}`
      : `${sentPrefix} ${code}`;
    els.lastAck.textContent = line;
    els.lastAck.classList.remove('hidden');
    clearPhotoFlow();
    els.photoInput.value = '';
  }
}

async function submitCode(code) {
  const trimmed = (code || '').trim();
  if (!trimmed) return;
  try {
    session.sendScan(trimmed);
    els.lastAck.textContent = `${sentPrefix} ${trimmed}`;
    els.lastAck.classList.remove('hidden');
    if (els.manualCode.value.trim() === trimmed) {
      els.manualCode.value = '';
    }
  } catch (e) {
    showFailed(String(e.message || e));
  }
}

function openPhotoCapture() {
  els.photoInput.value = '';
  els.photoInput.click();
}

async function onPhotoSelected(file) {
  if (!file) return;
  clearPhotoFlow();
  revokePreviewUrl();
  previewObjectUrl = URL.createObjectURL(file);
  els.photoPreview.src = previewObjectUrl;
  els.photoPreview.classList.remove('hidden');
  els.photoResult.classList.remove('hidden');
  els.decodeStatus.textContent = decodeReading;
  els.decodeStatus.classList.remove('hidden');
  els.decodeStatus.classList.remove('hint-error');

  try {
    const codes = await decodeBarcodesFromFile(file);
    if (codes.length === 0) {
      els.decodeStatus.textContent = decodeNone;
      els.decodeStatus.classList.add('hint-error');
      els.retryPhoto.textContent = retryPhoto;
      els.retryPhoto.classList.remove('hidden');
      return;
    }
    if (codes.length === 1) {
      showConfirmForCode(codes[0]);
      return;
    }
    els.decodeStatus.textContent = decodeMulti;
    pendingCode = null;
    els.detectedCode.classList.add('hidden');
    els.sendDetected.classList.add('hidden');
    els.retryPhoto.textContent = retryPhoto;
    els.retryPhoto.classList.remove('hidden');
    for (const code of codes) {
      const chip = document.createElement('button');
      chip.type = 'button';
      chip.className = 'chip';
      chip.textContent = code;
      chip.addEventListener('click', () => {
        els.multiPick.querySelectorAll('.chip').forEach((c) => c.classList.remove('chip-active'));
        chip.classList.add('chip-active');
        showConfirmForCode(code);
      });
      els.multiPick.appendChild(chip);
    }
    els.multiPick.classList.remove('hidden');
  } catch {
    els.decodeStatus.textContent = decodeNone;
    els.decodeStatus.classList.add('hint-error');
    els.retryPhoto.textContent = retryPhoto;
    els.retryPhoto.classList.remove('hidden');
  }
}

async function bootstrap() {
  launchParams = parseLaunchParams(window.location);
  els.pairBtn.addEventListener('click', connect);
  els.photoBtn.addEventListener('click', openPhotoCapture);
  els.retryPhoto.addEventListener('click', openPhotoCapture);
  els.photoInput.addEventListener('change', () => {
    const f = els.photoInput.files?.[0];
    onPhotoSelected(f);
  });
  els.sendDetected.addEventListener('click', () => {
    if (!pendingCode) return;
    submitCode(pendingCode);
  });
  els.manualSend.addEventListener('click', () => submitCode(els.manualCode.value));
  els.leaveBox.addEventListener('click', () => {
    session.dispose();
    launchParams = null;
    clearPhotoFlow();
    hideAll();
    els.status.textContent = 'Desconectado';
    els.connectFallback.classList.remove('hidden');
  });
  els.useLink.addEventListener('click', async () => {
    const parsed = parseShortLinkUrl(els.pasteLink.value);
    if (!parsed) {
      showFailed('Dirección inválida');
      return;
    }
    try {
      if (parsed.needsResolve) {
        launchParams = await resolveShortLink(parsed);
        window.history.replaceState({}, '', window.location.pathname + window.location.search);
      }
      await connect();
    } catch (e) {
      showFailed(String(e.message || e));
    }
  });

  if (launchParams) {
    await connect();
  } else {
    els.status.textContent = 'Conectar a la caja';
    els.connectFallback.classList.remove('hidden');
  }
}

bootstrap();