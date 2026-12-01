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
  decodeStatus: document.getElementById('decode_status'),
  multiPick: document.getElementById('multi_pick'),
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

function hideAll() {
  els.pairActions.classList.add('hidden');
  els.scanSection.classList.add('hidden');
  els.connectFallback.classList.add('hidden');
  els.error.classList.add('hidden');
  els.mode.classList.add('hidden');
}

function showConnected() {
  hideAll();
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

async function onPhotoSelected(file) {
  if (!file) return;
  els.decodeStatus.textContent = decodeReading;
  els.decodeStatus.classList.remove('hidden');
  els.multiPick.classList.add('hidden');
  els.multiPick.replaceChildren();
  try {
    const codes = await decodeBarcodesFromFile(file);
    if (codes.length === 0) {
      els.decodeStatus.textContent = decodeNone;
      return;
    }
    if (codes.length === 1) {
      els.decodeStatus.classList.add('hidden');
      await submitCode(codes[0]);
      return;
    }
    els.decodeStatus.textContent = decodeMulti;
    for (const code of codes) {
      const chip = document.createElement('button');
      chip.type = 'button';
      chip.className = 'chip';
      chip.textContent = code;
      chip.addEventListener('click', () => {
        els.multiPick.classList.add('hidden');
        submitCode(code);
      });
      els.multiPick.appendChild(chip);
    }
    els.multiPick.classList.remove('hidden');
  } catch {
    els.decodeStatus.textContent = decodeNone;
  } finally {
    els.photoInput.value = '';
  }
}

async function bootstrap() {
  launchParams = parseLaunchParams(window.location);
  els.pairBtn.addEventListener('click', connect);
  els.photoBtn.addEventListener('click', () => els.photoInput.click());
  els.photoInput.addEventListener('change', () => {
    const f = els.photoInput.files?.[0];
    onPhotoSelected(f);
  });
  els.manualSend.addEventListener('click', () => submitCode(els.manualCode.value));
  els.leaveBox.addEventListener('click', () => {
    session.dispose();
    launchParams = null;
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