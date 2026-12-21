// Signs an admin into the web build and returns the page (TOTP from the local QA secrets).
const L = require('./lib.js');
const SECRETS = '/tmp/qa_admin_secrets.json';
const BASE = 'http://localhost:5000';

const fs = require('fs');
const USED = '/tmp/qa_totp_used.json';

// The API refuses a code used before, so wait for a window no earlier sign-in used.
async function freshCode(email, secret) {
  for (;;) {
    const used = fs.existsSync(USED) ? JSON.parse(fs.readFileSync(USED, 'utf8')) : {};
    const code = L.totp(secret);
    const left = 30 - (Math.floor(Date.now() / 1000) % 30);
    if (used[email] !== code && left > 4) { used[email] = code; fs.writeFileSync(USED, JSON.stringify(used)); return code; }
    await new Promise(r => setTimeout(r, (left + 1) * 1000));
  }
}

async function adminPage(browser, email = 'super@pao.bd', opts = {}) {
  const p = await L.newPage(browser, { w: 1280, h: 800, ...opts });
  await L.open(p, BASE + '/login');
  await L.fill(p, 0, email); await L.fill(p, 1, process.env.SEED_ADMIN_PASSWORD);
  await L.click(p, 'Sign in', { exact: true }); await L.settle(p, 2500);
  const sec = require(SECRETS)[email];
  for (let attempt = 0; attempt < 6; attempt += 1) {
    if (attempt) { // another client used this window's code: start the sign-in again
      await L.open(p, BASE + '/login'); await L.fill(p, 0, email); await L.fill(p, 1, process.env.SEED_ADMIN_PASSWORD);
      await L.click(p, 'Sign in', { exact: true }); await L.settle(p, 2500);
    }
    const code = await freshCode(email, sec);
    await L.semantics(p);
    await p.locator('input').first().focus().catch(() => null);
    await p.keyboard.type(code, { delay: 60 }); await L.settle(p, 5000);
    if (!/login/.test(p.url())) return p;
  }
  throw new Error(`admin sign-in failed for ${email}`);
}
module.exports = { adminPage, BASE };
