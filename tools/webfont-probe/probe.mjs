// Открывает веб-клиент, пишет весь текст, который Flutter (CanvasKit) отдаёт в раскладку, и запросы шрифтов.
// Нужен, чтобы найти символ, ради которого движок тянет fonts/notosanssc (404 на workdesk.kz).
import { chromium } from 'playwright';
import fs from 'node:fs';
const url = process.env.PROBE_URL || 'https://workdesk.kz/web/';
const out = {};
for (const locale of ['ru-RU', 'en-US', 'kk-KZ']) {
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  const ctx = await browser.newContext({ locale, viewport: { width: 1280, height: 800 } });
  const page = await ctx.newPage();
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
  await page.screenshot({ path: `shot-${locale}.png` });
  const counts = {}; for (const f of fonts) counts[f] = (counts[f] || 0) + 1;
  out[locale] = { fonts: counts, texts: [...texts] };
  await browser.close();
}
fs.writeFileSync('probe.json', JSON.stringify(out, null, 1));
