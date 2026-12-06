// Тооны сүлжээ: serves the game and settles paid hints.
// A Usion wallet charge is only an escrow hold: unless this server settles the
// receipt, the platform refunds the player after 72h. A hint is delivered
// instantly, so it is settled right away. Needs Node 18+ (global fetch).
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = Number(process.env.PORT || process.argv[2]) || 8080;
const WALLET = process.env.USION_API || 'https://mobile.mongolai.mn';
const PAGE = path.join(__dirname, 'index.html');

function send(res, code, body, type = 'application/json; charset=utf-8') {
  res.writeHead(code, { 'Content-Type': type, 'Cache-Control': 'no-store' });
  res.end(typeof body === 'string' ? body : JSON.stringify(body));
}

function readJson(req, limit = 8192) {
  return new Promise((resolve, reject) => {
    let data = '';
    req.on('data', chunk => {
      data += chunk;
      if (data.length > limit) { reject(new Error('too large')); req.destroy(); }
    });
    req.on('end', () => { try { resolve(JSON.parse(data || '{}')); } catch (e) { reject(e); } });
    req.on('error', reject);
  });
}

async function settle(receiptToken) {
  const r = await fetch(WALLET + '/wallet/receipt/settle', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ receipt_token: receiptToken })
  });
  const j = await r.json().catch(() => ({}));
  return r.ok && (j.outcome === 'settled' || j.outcome === 'already_settled');
}

http.createServer(async (req, res) => {
  const url = new URL(req.url, 'http://localhost');
  if (req.method === 'GET' && url.pathname === '/health') return send(res, 200, { ok: true });
  if (req.method === 'POST' && url.pathname === '/api/purchase-hint') {
    try {
      const { receiptToken, level } = await readJson(req);
      if (typeof receiptToken !== 'string' || receiptToken.length < 20) return send(res, 400, { ok: false, error: 'bad receipt' });
      const ok = await settle(receiptToken);
      console.log(new Date().toISOString(), 'hint', 'level', Number(level) || '?', ok ? 'settled' : 'not settled');
      return send(res, ok ? 200 : 402, { ok });
    } catch (e) {
      console.error('purchase-hint failed', e.message);
      return send(res, 500, { ok: false });
    }
  }
  if (req.method === 'GET' && (url.pathname === '/' || url.pathname === '/index.html')) {
    return fs.readFile(PAGE, (err, buf) => err ? send(res, 500, 'error', 'text/plain') : send(res, 200, buf.toString('utf8'), 'text/html; charset=utf-8'));
  }
  send(res, 404, { ok: false });
}).listen(PORT, () => console.log('too_suljee on :' + PORT));
