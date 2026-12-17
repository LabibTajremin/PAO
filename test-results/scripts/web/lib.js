// Shared Playwright helpers for the Flutter web builds: semantics, typing, rows.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const ROOT = path.resolve(__dirname, '../..');
const SHOTS = path.join(ROOT, 'evidence/screens');
fs.mkdirSync(SHOTS, { recursive: true });
fs.mkdirSync(path.join(ROOT, 'raw'), { recursive: true });

function totp(secret) {
  const alph = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  let bits = '';
  for (const c of secret.replace(/=+$/, '').toUpperCase()) bits += alph.indexOf(c).toString(2).padStart(5, '0');
  const key = Buffer.from(bits.match(/.{8}/g).map(b => parseInt(b, 2)));
  const ctr = Buffer.alloc(8); ctr.writeBigUInt64BE(BigInt(Math.floor(Date.now() / 30000)));
  const h = crypto.createHmac('sha1', key).update(ctr).digest();
  const o = h[h.length - 1] & 15;
  return String(((h.readUInt32BE(o) & 0x7fffffff) % 1e6)).padStart(6, '0');
}

class Recorder {
  constructor(suite, prefix, area) {
    this.file = path.join(ROOT, 'raw', `${suite}.jsonl`);
    // QA_APPEND=1 resumes an interrupted run: keep its rows and continue the numbering.
    const keep = process.env.QA_APPEND === '1' && fs.existsSync(this.file);
    if (!keep) fs.writeFileSync(this.file, '');
    this.prefix = prefix; this.area = area;
    this.n = keep ? fs.readFileSync(this.file, 'utf8').split('\n').filter(Boolean).length : 0;
  }
  add(r) {
    this.n += 1;
    const row = { ID: `${this.prefix}-${String(this.n).padStart(4, '0')}`, Area: this.area, 'Screen ID': '', Feature: '',
      'Test case': '', Type: 'E2E', Steps: '', 'Test data': '', Expected: '', Actual: '', Status: 'Pass', Path: '',
      'Figma node': '', 'Language/Mode/Size': '', Evidence: '', ...r };
    fs.appendFileSync(this.file, JSON.stringify(row) + '\n');
    return row;
  }
}

async function launch() { return chromium.launch(); }

async function newPage(browser, { w = 390, h = 844, lang = 'en', theme = 'light' } = {}) {
  const ctx = await browser.newContext({ viewport: { width: w, height: h }, locale: lang === 'bn' ? 'bn-BD' : 'en-US' });
  await ctx.addInitScript(([l, t]) => {
    localStorage.setItem('flutter.pao.language', JSON.stringify(l));
    localStorage.setItem('flutter.pao.theme', JSON.stringify(t));
  }, [lang, theme]);
  const page = await ctx.newPage();
  page.errors = [];
  page.on('pageerror', e => page.errors.push(String(e).slice(0, 200)));
  page.on('response', r => { if (r.status() >= 500) page.errors.push(`HTTP ${r.status()} ${r.url()}`); });
  return page;
}

async function semantics(page) {
  await page.evaluate(() => { const e = document.querySelector('flt-semantics-placeholder'); if (e) e.click(); });
  await page.waitForTimeout(400);
}

async function open(page, url, wait = 2500) {
  await page.goto(url, { waitUntil: 'networkidle' }).catch(() => {});
  await page.waitForTimeout(wait);
  await semantics(page);
}

async function settle(page, ms = 1200) { await page.waitForTimeout(ms); await semantics(page); }

// Visible text of the semantics tree: what a screen reader (and a user) reads.
async function texts(page) {
  return page.$$eval('flt-semantics', els => {
    const out = [];
    for (const e of els) {
      const a = e.getAttribute('aria-label'); if (a) out.push(a);
      const own = [...e.childNodes].filter(n => n.nodeType === 3).map(n => n.textContent).join('');
      if (own) out.push(own);
      if (!e.querySelector('flt-semantics')) out.push(e.textContent || '');
    }
    return [...new Set(out.map(s => s.trim()).filter(Boolean))];
  });
}

async function has(page, re) { return (await texts(page)).some(t => re.test(t)); }

async function click(page, label, { exact = false, nth = 0 } = {}) {
  const loc = page.locator('flt-semantics[role="button"], flt-semantics[role="tab"], flt-semantics[role="link"], flt-semantics[role="menuitem"], flt-semantics[role="checkbox"], flt-semantics[role="radio"], flt-semantics[role="switch"], flt-semantics[role="option"], flt-semantics[flt-tappable], flt-semantics')
    .filter({ hasText: exact ? new RegExp(`^${label}$`) : label });
  const byAria = page.locator(`flt-semantics[aria-label${exact ? '' : '*'}="${label}"]`);
  const target = (await byAria.count()) ? byAria.nth(nth) : loc.last();
  if (!(await target.count())) return false;
  await target.click({ timeout: 4000 }).catch(() => null);
  await settle(page);
  return true;
}

// Flutter re-creates its hidden <input> on focus, so Playwright's fill() can miss; type the
// text and read it back instead.
async function typeInto(page, el, value) {
  for (let i = 0; i < 2; i += 1) {
    await el.click({ timeout: 3000 }).catch(() => null);
    await page.waitForTimeout(200);
    await page.keyboard.press('Control+A'); await page.keyboard.press('Backspace');
    if (value) await page.keyboard.insertText(value);
    await page.waitForTimeout(200);
    const got = await page.evaluate(() => (document.activeElement && 'value' in document.activeElement) ? document.activeElement.value : null);
    if (got === value) return true;
  }
  return false;
}

async function fill(page, index, value) {
  const inputs = page.locator('input, textarea');
  if ((await inputs.count()) <= index) return false;
  return typeInto(page, inputs.nth(index), value);
}

async function shot(page, name) {
  const f = path.join(SHOTS, `${name}.png`);
  await page.screenshot({ path: f });
  return `test-results/evidence/screens/${name}.png`;
}

// Text clipped by an ellipsis or overflowing its box in the semantics layer.
async function overflow(page) {
  return page.$$eval('flt-semantics', els => els.filter(e => {
    const r = e.getBoundingClientRect();
    // Content below the fold scrolls inside Flutter's canvas; only a sideways spill is a defect.
    return r.width > 0 && r.right > window.innerWidth + 1;
  }).map(e => (e.getAttribute('aria-label') || e.textContent || '').trim().slice(0, 40)).filter(Boolean));
}

module.exports = { typeInto, totp, Recorder, launch, newPage, semantics, open, settle, texts, has, click, fill, shot, overflow, ROOT };
