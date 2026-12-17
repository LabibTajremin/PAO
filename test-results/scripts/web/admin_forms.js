// Admin web forms and dialogs: sign-in validation, create dialogs (empty, cancel, long,
// Bangla, valid), confirmation dialogs (suspend/ban/approve/reject/resolve) on both paths.
const L = require('./lib.js');
const { adminPage, BASE } = require('./admin_login.js');

const REC = new L.Recorder('web_admin_forms', 'WFRM', 'Admin');
const DIALOG = 'flt-semantics[role="alertdialog"], flt-semantics[role="dialog"]';
const ERRTEXT = /required|enter|can.t be empty|too long|invalid|at least|must|choose|pick|add a/i;
const rnd = () => Math.random().toString(36).slice(2, 7);

function add(r) { return REC.add({ 'Language/Mode/Size': 'en/light/1280x800', Type: 'E2E', ...r }); }
async function btn(p, label, scope = 'flt-semantics') {
  const l = p.locator(`${scope} flt-semantics[role="button"], ${scope}[role="button"]`).filter({ hasText: new RegExp(`^${label}$`) });
  return (await l.count()) ? l.last() : p.locator('flt-semantics[role="button"]').filter({ hasText: new RegExp(label) }).last();
}
async function press(p, label) { const b = await btn(p, label); if (!(await b.count())) return false; await b.click({ timeout: 3000 }).catch(() => null); await L.settle(p, 1500); return true; }
async function dialogOpen(p) { return (await p.locator(DIALOG).count()) > 0; }
async function inputs(p) { return p.locator(`${DIALOG} input, ${DIALOG} textarea`).count().then(n => n ? p.locator(`${DIALOG} input, ${DIALOG} textarea`) : p.locator('input, textarea')); }
async function typeAll(p, values) {
  const ins = await inputs(p); const n = await ins.count();
  for (let i = 0; i < Math.min(n, values.length); i += 1) { if (values[i] === null) continue; await L.typeInto(p, ins.nth(i), values[i]); }
}

async function loginTests(b) {
  const p = await L.newPage(b, { w: 1280, h: 800 });
  const cases = [['', '', 'both fields empty', false], ['not-an-email', 'x', 'malformed email', false],
    ['super@pao.bd', 'wrong-password-123', 'wrong password', false], ['nobody@pao.bd', 'whatever123', 'unknown account', false],
    ['super@pao.bd', process.env.SEED_ADMIN_PASSWORD, 'right password (moves to code step)', true]];
  for (const [e, pw, kind, good] of cases) {
    await L.open(p, BASE + '/login', 2500);
    await L.fill(p, 0, e); await L.fill(p, 1, pw); await press(p, 'Sign in'); await L.settle(p, 2000);
    const t = await L.texts(p);
    const codeStep = (await p.locator('input').count()) === 1 && t.some(x => /code|authenticator/i.test(x));
    const msg = t.filter(x => ERRTEXT.test(x) || /incorrect|wrong|didn.t match|not recognised|check/i.test(x));
    const ok = good ? codeStep : !codeStep && msg.length > 0;
    add({ 'Screen ID': 'A01', Feature: 'Sign in', 'Test case': `Sign in: ${kind}`, Steps: 'Open /login; enter email and password; Sign in', 'Test data': `${e} / ${pw ? '(password)' : '(empty)'}`,
      Expected: good ? 'Authenticator code step' : 'Stays on the form with a clear message', Actual: `codeStep=${codeStep} message=${msg.slice(0, 2).join(' | ')}`,
      Status: ok ? 'Pass' : 'Fail', Path: 'route /login', Evidence: ok ? '' : await L.shot(p, `frm_login_${kind.replace(/\W+/g, '')}`) });
  }
  for (const [code, kind] of [['000000', 'wrong code'], ['12', 'short code']]) {
    await p.locator('input').first().focus().catch(() => null); await p.keyboard.type(code, { delay: 60 }); await L.settle(p, 2500);
    const t = await L.texts(p);
    const ok = /login/.test(p.url()) && t.some(x => /wrong|incorrect|invalid|try again|didn.t|6/i.test(x));
    add({ 'Screen ID': 'A01', Feature: 'Sign in', 'Test case': `Authenticator step: ${kind}`, Steps: 'After password, type the code', 'Test data': code,
      Expected: 'Not signed in; a message says the code is wrong', Actual: `url=${p.url().replace(BASE, '')} labels=${t.slice(0, 4).join(' | ')}`,
      Status: ok ? 'Pass' : 'Fail', Path: 'route /login', Evidence: ok ? '' : await L.shot(p, `frm_totp_${kind.replace(/\W+/g, '')}`) });
    await L.open(p, BASE + '/login', 2000); await L.fill(p, 0, 'super@pao.bd'); await L.fill(p, 1, process.env.SEED_ADMIN_PASSWORD); await press(p, 'Sign in');
  }
  await p.context().close();
}

async function createDialog(p, { route, sid, open, valid, listHint }) {
  const feature = `${route} "${open}" dialog`;
  const start = async () => { await L.open(p, BASE + route, 3000); return press(p, open); };
  // empty save
  await start(); await press(p, 'Save');
  let t = await L.texts(p); let still = await dialogOpen(p);
  add({ 'Screen ID': sid, Feature: feature, 'Test case': 'Save with every field empty is refused', Type: 'Edge', Steps: `Open ${route}; ${open}; Save`,
    Expected: 'Dialog stays open with field messages', Actual: `dialogOpen=${still} messages=${t.filter(x => ERRTEXT.test(x)).slice(0, 3).join(' | ')}`,
    Status: still && t.some(x => ERRTEXT.test(x)) ? 'Pass' : 'Fail', Path: `route ${route}`, Evidence: await L.shot(p, `frm_${route.replace(/\W+/g, '')}_empty`) });
  await p.keyboard.press('Escape'); await L.settle(p, 600);
  // cancel
  const name = `QA web ${rnd()}`;
  await start(); await typeAll(p, valid(name)); await press(p, 'Cancel');
  await L.settle(p, 1200); still = await dialogOpen(p);
  let listed = await L.has(p, new RegExp(name));
  add({ 'Screen ID': sid, Feature: feature, 'Test case': 'Cancel closes without saving', Steps: `${open}; fill; Cancel`, 'Test data': name,
    Expected: 'Dialog closes; nothing added', Actual: `dialogOpen=${still} added=${listed}`, Status: !still && !listed ? 'Pass' : 'Fail', Path: `route ${route}` });
  // too long
  await start(); await typeAll(p, valid('x'.repeat(400))); await press(p, 'Save');
  t = await L.texts(p); still = await dialogOpen(p);
  const longListed = await L.has(p, /x{60}/);
  add({ 'Screen ID': sid, Feature: feature, 'Test case': '400-character name is limited or refused', Type: 'Edge', Steps: `${open}; 400 × "x"; Save`,
    'Test data': 'x × 400', Expected: 'Field limit or a message; no 5xx', Actual: `dialogOpen=${still} saved=${longListed} errors=${p.errors.slice(-1)} msg=${t.filter(x => ERRTEXT.test(x)).slice(0, 2).join(' | ')}`,
    Status: !p.errors.some(e => /HTTP 5/.test(e)) && (still || !longListed) ? 'Pass' : 'Fail', Path: `route ${route}`,
    Evidence: await L.shot(p, `frm_${route.replace(/\W+/g, '')}_long`) });
  await p.keyboard.press('Escape'); await L.settle(p, 600);
  // valid
  p.errors.length = 0;
  await start(); await typeAll(p, valid(name)); await press(p, 'Save'); await L.settle(p, 2000);
  still = await dialogOpen(p);
  await L.open(p, BASE + route, 3000);
  listed = await L.has(p, new RegExp(name));
  add({ 'Screen ID': sid, Feature: feature, 'Test case': 'Valid save adds the item (English + Bangla)', Steps: `${open}; fill English and Bangla; Save; reload`,
    'Test data': `${name} / বাংলা নাম`, Expected: 'Dialog closes; item listed after reload', Actual: `dialogOpen=${still} listed=${listed} errors=${p.errors.slice(0, 2)}`,
    Status: !still && listed ? 'Pass' : 'Fail', Path: `route ${route}`, Evidence: await L.shot(p, `frm_${route.replace(/\W+/g, '')}_saved`) });
}

async function confirmFlow(p, { url, sid, feature, action, confirm, reasonNeeded, after }) {
  await L.open(p, BASE + url, 3000);
  const has = await press(p, action);
  let open = await dialogOpen(p);
  if (!has) { add({ 'Screen ID': sid, Feature: feature, 'Test case': `"${action}" is available`, Expected: 'Button present', Actual: 'not found', Status: 'Fail', Path: `route ${url}`, Evidence: await L.shot(p, `frm_${feature.replace(/\W+/g, '')}_nobtn`) }); return; }
  await press(p, 'Cancel'); const closed = !(await dialogOpen(p));
  add({ 'Screen ID': sid, Feature: feature, 'Test case': `${action}: Cancel leaves the record unchanged`, Steps: `Open ${url}; ${action}; Cancel`,
    Expected: 'Confirmation dialog, then closes with no change', Actual: `dialogShown=${open} closed=${closed}`, Status: open && closed ? 'Pass' : 'Fail', Path: `route ${url}` });
  if (reasonNeeded) {
    await press(p, action); await press(p, confirm);
    const t = await L.texts(p); open = await dialogOpen(p);
    add({ 'Screen ID': sid, Feature: feature, 'Test case': `${action} without a reason is refused`, Type: 'Edge', Steps: `${action}; leave reason empty; ${confirm}`,
      Expected: 'Dialog stays; asks for a reason', Actual: `dialogOpen=${open} msg=${t.filter(x => ERRTEXT.test(x)).slice(0, 2).join(' | ')}`,
      Status: open ? 'Pass' : 'Fail', Path: `route ${url}`, Evidence: await L.shot(p, `frm_${feature.replace(/\W+/g, '')}_noreason`) });
    if (!open) return;
    await typeAll(p, ['QA: ভুল তথ্য — wrong details']);
  } else { await press(p, action); }
  p.errors.length = 0;
  await press(p, confirm); await L.settle(p, 2500);
  await L.open(p, BASE + url, 3000);
  const t2 = await L.texts(p);
  const ok = t2.some(x => after.test(x)) && !p.errors.some(e => /HTTP 5/.test(e));
  add({ 'Screen ID': sid, Feature: feature, 'Test case': `${action}: confirm succeeds and shows the new state`, Steps: `${action}; ${reasonNeeded ? 'reason; ' : ''}${confirm}; reload`,
    Expected: `Record shows ${after}`, Actual: `matched=${ok} labels=${t2.filter(x => after.test(x)).slice(0, 2).join(' | ')} errors=${p.errors.slice(0, 2)}`,
    Status: ok ? 'Pass' : 'Fail', Path: `route ${url}`, Evidence: await L.shot(p, `frm_${feature.replace(/\W+/g, '')}_done`) });
}

async function firstDetail(p, list, hint) {
  await L.open(p, BASE + list, 3000);
  await p.locator('flt-semantics[role="button"]').filter({ hasText: hint }).first().click({ timeout: 3000 }).catch(() => null);
  await L.settle(p, 2000);
  return p.url().replace(BASE, '');
}

(async () => {
  const b = await L.launch();
  await loginTests(b);
  const p = await adminPage(b);
  await createDialog(p, { route: '/catalog/licence-types', sid: 'A03', open: 'New licence type', valid: n => [n, 'লাইসেন্স কিউএ'] });
  await createDialog(p, { route: '/catalog', sid: 'A03', open: 'New category', valid: n => [n, 'কিউএ বিভাগ', 'qa-icon'] });
  await createDialog(p, { route: '/catalog/banners', sid: 'A03', open: 'New banner', valid: n => [n, 'কিউএ ব্যানার', null, null, null] });
  // full-page form with no fields filled
  await L.open(p, BASE + '/catalog', 3000); await press(p, 'New service'); await press(p, 'Save');
  let t = await L.texts(p);
  add({ 'Screen ID': 'A04', Feature: 'New service', 'Test case': 'Save with empty names is refused', Type: 'Edge', Steps: 'Catalog; New service; Save',
    Expected: 'Stays on the form with messages', Actual: `url=${p.url().replace(BASE, '')} msg=${t.filter(x => ERRTEXT.test(x)).slice(0, 3).join(' | ')}`,
    Status: /services\/new/.test(p.url()) && t.some(x => ERRTEXT.test(x)) ? 'Pass' : 'Fail', Path: 'route /catalog/services/new', Evidence: await L.shot(p, 'frm_newservice_empty') });
  await L.open(p, BASE + '/level2', 3000); await press(p, 'Schedule session'); await press(p, 'Schedule');
  t = await L.texts(p);
  add({ 'Screen ID': 'A07', Feature: 'Schedule Level 2', 'Test case': 'Schedule without a provider is refused', Type: 'Edge', Steps: 'Level 2; Schedule session; Schedule',
    Expected: 'Dialog stays; asks for a provider', Actual: `dialogOpen=${await dialogOpen(p)} msg=${t.filter(x => ERRTEXT.test(x)).slice(0, 2).join(' | ')}`,
    Status: (await dialogOpen(p)) ? 'Pass' : 'Fail', Path: 'route /level2', Evidence: await L.shot(p, 'frm_level2_empty') });
  await p.keyboard.press('Escape');
  await L.open(p, BASE + '/settings/roles', 3000); await press(p, 'Edit role'); const eo = await dialogOpen(p); await press(p, 'Cancel');
  add({ 'Screen ID': 'A12', Feature: 'Roles', 'Test case': 'Edit role opens and Cancel closes', Steps: 'Settings → Roles; Edit role; Cancel', Expected: 'Dialog then closed',
    Actual: `opened=${eo} closed=${!(await dialogOpen(p))}`, Status: eo && !(await dialogOpen(p)) ? 'Pass' : 'Fail', Path: 'route /settings/roles' });
  // confirmations on real records
  const cust = await firstDetail(p, '/customers', '+880');
  await confirmFlow(p, { url: cust, sid: 'A09', feature: 'Customer suspend', action: 'Suspend', confirm: 'Suspend', reasonNeeded: true, after: /Suspended/i });
  const cust2 = await firstDetail(p, '/customers', 'Active');
  await confirmFlow(p, { url: cust2, sid: 'A09', feature: 'Customer ban', action: 'Ban', confirm: 'Ban', reasonNeeded: true, after: /Banned/i });
  const comp = await firstDetail(p, '/complaints', 'Open');
  await confirmFlow(p, { url: comp, sid: 'A11', feature: 'Complaint resolve', action: 'Resolve', confirm: 'Resolve', reasonNeeded: true, after: /Resolved/i });
  const ver = await firstDetail(p, '/verification', '+880');
  await confirmFlow(p, { url: ver, sid: 'A06', feature: 'Verification reject', action: 'Reject', confirm: 'Reject', reasonNeeded: true, after: /Rejected|Not approved/i });
  await L.open(p, BASE + ver, 3000); p.errors.length = 0; await press(p, 'Approve'); if (await dialogOpen(p)) await press(p, 'Approve');
  await L.open(p, BASE + ver, 3000); t = await L.texts(p);
  add({ 'Screen ID': 'A06', Feature: 'Verification approve', 'Test case': 'Approve marks the item approved', Steps: `Open ${ver}; Approve`, Expected: 'Item shows Approved',
    Actual: `approved=${t.some(x => /Approved/.test(x))} errors=${p.errors.slice(0, 2)}`, Status: t.some(x => /Approved/.test(x)) ? 'Pass' : 'Fail', Path: `route ${ver}`,
    Evidence: await L.shot(p, 'frm_verification_approve') });
  await b.close();
  console.log('rows', REC.n);
})();
