// Открывает веб-клиент, пишет весь текст, который Flutter (CanvasKit) отдаёт в раскладку, и запросы шрифтов.
// Нужен, чтобы найти символ, ради которого движок тянет fonts/notosanssc (404 на workdesk.kz).
import { chromium } from 'playwright';
import fs from 'node:fs';
const url = process.env.PROBE_URL || 'https://workdesk.kz/web/';
const out = {};
// Варианты: обычный запуск по языкам и A/B для ru: строку empty_recent_tip подменяем в rustdesk-web-core.js
const RU_TIP = 'Нет последних сеансов!\nПора спланировать новый.';
const runs = [['ru-RU', null], ['en-US', null], ['kk-KZ', null], ['uk-UA', null]];
for (const [locale, tip] of runs) {
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  const ctx = await browser.newContext({ locale, viewport: { width: 1280, height: 800 } });
  const page = await ctx.newPage();
  // Метка в движке Flutter: какие кодовые точки он считает недостающими (функция подбора Noto-шрифтов)
  const logs = [];
  page.on('console', (m) => { const t = m.text(); if (t.startsWith('WDMISS ') || /Noto/.test(t)) logs.push(t); });
  await page.route('**/main.dart.js', async (route) => {
    const r = await route.fetch(); const body = await r.text();
    const sig = process.env.MISS_SIG || 'b0A(a){var s,r,q,p,o,n,m,l,k,j,i,h,g,f=this,';
    const patched = body.replace(sig, sig.replace('{', "{console.log('WDMISS '+JSON.stringify(Array.from(a)));"));
    await route.fulfill({ response: r, body: patched, headers: { ...r.headers(), 'content-type': 'text/javascript; charset=utf-8' } });
  });
  if (tip !== null) await page.route('**/js/rustdesk-web-core.js', async (route) => {
    const r = await route.fetch(); const body = await r.text();
    await route.fulfill({ response: r, body: body.split(RU_TIP).join(tip), headers: { ...r.headers(), 'content-type': 'text/javascript; charset=utf-8' } });
  });
  const fonts = []; const texts = new Set();
  page.on('request', r => { if (/fonts\/|\.ttf|\.otf|\.woff/.test(r.url())) fonts.push(r.url().replace(/^https?:\/\/[^/]+/, '')); });
  await page.exposeFunction('__probeText', t => texts.add(t));
  await page.addInitScript(() => {
    const wrap = ck => {
      try {
        const P = ck.ParagraphBuilder && ck.ParagraphBuilder.prototype;
        if (P && !P.__probed) { const o = P.addText; P.addText = function (t) { try { window.__probeText(String(t)); } catch (e) {} return o.call(this, t); }; P.__probed = 1; }
      } catch (e) {}
      return ck;
    };
    let v; Object.defineProperty(window, 'flutterCanvasKit', { configurable: true, get: () => v, set: x => { v = wrap(x); } });
  });
  await page.goto(url, { waitUntil: 'load' });
  // /web/ закрыт входом консоли: служебная учётка CI (секреты WORKDESK_CI_USER/PASSWORD)
  const pw = page.locator('input[autocomplete=current-password]');
  if (await pw.count()) {
    const form = page.locator('form', { has: pw });
    await form.locator('input:not([type=password]):not([type=hidden])').first().fill(process.env.CI_USER || '');
    await pw.fill(process.env.CI_PASSWORD || '');
    await Promise.all([page.waitForLoadState('load'), form.locator('button[type=submit], button').first().click()]);
    await page.waitForTimeout(3000);
    if (!page.url().includes('/web/')) await page.goto(url, { waitUntil: 'load' });
  }
  await page.waitForTimeout(20000);
  const key = tip === null ? locale : `${locale} tip=${JSON.stringify(tip)}`;
  await page.screenshot({ path: `shot-${runs.findIndex(r => r[0] === locale && r[1] === tip)}.png` });
  const counts = {}; for (const f of fonts) counts[f] = (counts[f] || 0) + 1;
  const label = await page.evaluate(() => document.getElementById('rd-source')?.textContent ?? '');
  out[key] = { fonts: counts, texts: [...texts], logs: [...new Set(logs)], label };
  await browser.close();
}
fs.writeFileSync('probe.json', JSON.stringify(out, null, 1));
