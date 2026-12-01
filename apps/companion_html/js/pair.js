export function parseLaunchParams(location) {
  const q = new URLSearchParams(location.search);
  const storeId = q.get('storeId');
  const mode = q.get('mode');
  const pairingCode = q.get('pairingCode');
  if (!storeId || !mode || !pairingCode) return null;
  const base = `${location.protocol}//${location.host}`;
  return { storeId, mode, pairingCode, posBase: base };
}

export function parseShortLinkUrl(raw) {
  try {
    const u = new URL(raw.trim());
    if (!u.pathname.startsWith('/c/')) return null;
    const code = u.pathname.replace(/^\/c\//, '').split('/')[0];
    if (!code) return null;
    return { posBase: `${u.protocol}//${u.host}`, pairingCode: code, needsResolve: true };
  } catch {
    return null;
  }
}

export class CompanionSession {
  constructor() {
    this.token = null;
    this.ws = null;
    this.onMessage = null;
  }

  async pair(params) {
    const uri = `${params.posBase}/v0/stores/${encodeURIComponent(params.storeId)}/companion/pair`;
    const res = await fetch(uri, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        pairingCode: params.pairingCode,
        mode: params.mode,
      }),
    });
    if (!res.ok) {
      throw new Error(`Emparejamiento falló (${res.status})`);
    }
    const body = await res.json();
    this.token = body.token;
    const wsScheme = params.posBase.startsWith('https') ? 'wss' : 'ws';
    const host = new URL(params.posBase).host;
    const wsUrl = `${wsScheme}://${host}${body.wsPath}?token=${encodeURIComponent(this.token)}`;
    await this._openWebSocket(wsUrl);
  }

  _openWebSocket(wsUrl) {
    return new Promise((resolve, reject) => {
      const ws = new WebSocket(wsUrl);
      ws.onopen = () => {
        this.ws = ws;
        resolve();
      };
      ws.onerror = () => reject(new Error('WebSocket falló'));
      ws.onmessage = (ev) => {
        if (this.onMessage) this.onMessage(ev.data);
      };
    });
  }

  sendScan(code) {
    if (!this.ws || this.ws.readyState !== WebSocket.OPEN) {
      throw new Error('Sin WebSocket activo');
    }
    this.ws.send(JSON.stringify({ type: 'scan', code: code.trim() }));
  }

  dispose() {
    this.ws?.close();
    this.ws = null;
    this.token = null;
  }
}