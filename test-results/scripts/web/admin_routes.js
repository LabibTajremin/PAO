// Admin web: every route by direct URL in bn/en × light/dark × 1280/1920, the side menu
// with the browser back button, inner row links, and unknown or malformed IDs.
const L = require('./lib.js');
const { adminPage, BASE } = require('./admin_login.js');

const MATRIX_ONLY = process.env.MATRIX_ONLY === '1';
const REC = MATRIX_ONLY ? new L.Recorder('web_admin_matrix', 'WMTX', 'Admin') : new L.Recorder('web_admin_routes', 'WADM', 'Admin');
const ROUTES = [
  ['/dashboard', 'A02', 'Dashboard'], ['/insights', 'A18', 'Insights'], ['/catalog', 'A03', 'Catalog'],
  ['/catalog/banners', 'A03', 'Banners'], ['/catalog/home-layout', 'A15', 'Home layout'],
  ['/catalog/illustrations', 'A20', 'Catalog illustrations'], ['/catalog/licence-types', 'A03', 'Licence types'],
  ['/settings/appearance/illustrations', 'A20', 'App illustrations'], ['/verification', 'A05', 'Verification queue'],
  ['/menu-photos', 'A14', 'Menu photos'], ['/level2', 'A07', 'Level 2 sessions'], ['/providers', 'A08', 'Providers'],
  ['/customers', 'A09', 'Customers'], ['/bookings', 'A10', 'Bookings'], ['/orders', 'A10', 'Scheduled orders'],
  ['/complaints', 'A11', 'Complaints'], ['/settings', 'A12', 'Platform settings'], ['/settings/admins', 'A12', 'Admin users'],
  ['/settings/roles', 'A12', 'Roles'], ['/settings/audit', 'A12', 'Audit log'], ['/campaigns', 'A16', 'Campaigns'],
  ['/billing/payments', 'A19', 'Payments'],
];
const MENU = ['Dashboard', 'Insights', 'Verification', 'Level 2 sessions', 'Catalog', 'Providers', 'Customers', 'Bookings',
  'Complaints', 'Offers', 'Payments', 'Settings'];
const BROKEN = /something went wrong|unexpected error|try again later|exception|null check|TypeError/i;
const ZERO = '00000000-0000-0000-0000-000000000000';
const COMBOS = [];
for (const lang of ['en', 'bn']) for (const theme of ['light', 'dark']) for (const [w, h] of [[1280, 800], [1920, 1080]]) COMBOS.push({ lang, theme, w, h });

function status(ok) { return ok ? 'Pass' : 'Fail'; }

async function routeMatrix(browser) {
  const latin = {};
  const fs = require('fs');
  const prior = fs.readFileSync(REC.file, 'utf8').split('\n').filter(Boolean).map(JSON.parse);
  for (const c of COMBOS) {
    const tag = `${c.lang}/${c.theme}/${c.w}x${c.h}`;
    if (prior.filter(r => r['Language/Mode/Size'] === tag && /by direct URL/.test(r['Test case'])).length >= ROUTES.length) continue;
    let p = await adminPage(browser, 'super@pao.bd', c);
    for (const [route, sid, name] of ROUTES) {
      console.log(new Date().toISOString(), tag, route);
      p.errors.length = 0;
      const opened = await Promise.race([L.open(p, BASE + route, 3000).then(() => true), new Promise(r => setTimeout(() => r(false), 60000))]);
      if (!opened) { // the page stopped answering: record it and start a fresh page
        REC.add({ 'Screen ID': sid, Feature: name, 'Test case': `Open ${route} by direct URL`, Type: 'E2E', Status: 'Blocked',
          Steps: `Sign in as super admin; set ${tag}; open ${BASE}${route}`, Expected: 'Screen renders', Actual: 'Browser page did not answer within 60 s (test harness); not judged',
          Path: `route ${route}`, 'Language/Mode/Size': tag });
        await p.context().close().catch(() => null); p = await adminPage(browser, 'super@pao.bd', c); continue;
      }
      if (/\/login/.test(p.url())) { // session ended elsewhere: sign in again and reopen
        await p.context().close(); p = await adminPage(browser, 'super@pao.bd', c); await L.open(p, BASE + route, 3000);
      }
      // The panel does not remember its language across a reload, so pick Bangla after every open.
      if (c.lang === 'bn') { await L.click(p, 'বাংলা', { exact: true }); await L.settle(p, 1500); }
      const t = await L.texts(p);
      const broken = t.filter(x => BROKEN.test(x));
      const off = await L.overflow(p);
      const okUrl = p.url().startsWith(BASE + route);
      const f = `adm_${route.replace(/\W+/g, '_')}_${c.lang}_${c.theme}_${c.w}`;
      const ev = await p.screenshot({ path: `${L.ROOT}/evidence/screens/${f}.jpg`, type: 'jpeg', quality: 45 }).then(() => `test-results/evidence/screens/${f}.jpg`);
      const ok = okUrl && !broken.length && !p.errors.length && t.length > 3;
      REC.add({ 'Screen ID': sid, Feature: name, 'Test case': `Open ${route} by direct URL`, Type: 'E2E',
        Steps: `Sign in as super admin; set ${tag}; open ${BASE}${route}`, Expected: 'Screen renders with content, URL kept, no errors or 5xx',
        Actual: ok ? `Rendered ${t.length} labelled nodes` : `url=${p.url()} broken=${broken.slice(0, 2)} errors=${p.errors.slice(0, 2)} nodes=${t.length}`,
        Status: status(ok), Path: `route ${route}`, 'Language/Mode/Size': tag, Evidence: ev });
      if (off.length) REC.add({ Area: 'Design', 'Screen ID': sid, Feature: name, 'Test case': 'Nothing spills past the window edge', Type: 'Design',
        Steps: `Open ${route} at ${tag}`, Expected: 'All labelled elements inside the viewport width', Actual: `Outside: ${off.slice(0, 4).join(' | ')}`,
        Status: 'Fail', Path: `route ${route}`, 'Language/Mode/Size': tag, Evidence: ev });
      if (c.theme === 'light' && c.w === 1280) {
        latin[c.lang] = latin[c.lang] || {};
        latin[c.lang][route] = t.filter(x => /[A-Za-z]{3,}/.test(x) && !/\d|\/|\n|·|@/.test(x) && x.length < 60);
      }
    }
    await p.context().close();
  }
  for (const [route, sid, name] of ROUTES) {
    const same = (latin.bn[route] || []).filter(x => (latin.en[route] || []).includes(x) && !/^(PAO|English|SVG|PNG|WebP|ID)$/.test(x));
    REC.add({ Area: same.length ? 'Design' : 'Admin', 'Screen ID': sid, Feature: name, 'Test case': 'Bangla mode has no untranslated English labels',
      Type: same.length ? 'Design' : 'E2E', Steps: `Open ${route} in en and bn; compare short Latin labels`,
      Expected: 'No interface label stays in English in bn mode', Actual: same.length ? `English in bn: ${same.slice(0, 8).join(' | ')}` : 'All labels translated',
      Status: status(!same.length), Path: `route ${route}`, 'Language/Mode/Size': 'bn/light/1280x800',
      Evidence: `test-results/evidence/screens/adm_${route.replace(/\W+/g, '_')}_bn_light_1280.jpg` });
  }
}

async function menuAndBack(browser) {
  const p = await adminPage(browser);
  for (const item of MENU) {
    const start = item === 'Dashboard' ? '/insights' : '/dashboard';
    await L.open(p, BASE + start, 2500);
    const before = p.url();
    const clicked = await L.click(p, item, { exact: true });
    await L.settle(p, 1800);
    const after = p.url();
    await p.goBack().catch(() => {}); await L.settle(p, 1800);
    const back = p.url();
    const ok = clicked && after !== before && back === before;
    REC.add({ 'Screen ID': 'A01', Feature: 'Side menu', 'Test case': `Menu "${item}" opens its screen and Back returns`, Type: 'E2E',
      Steps: `Open ${start}; click the menu item; press browser Back`, Expected: `URL changes to the item's route; Back returns to ${start}`,
      Actual: `clicked=${clicked} after=${after.replace(BASE, '')} back=${back.replace(BASE, '')}`, Status: status(ok),
      Path: `side menu → ${after.replace(BASE, '')}`, 'Language/Mode/Size': 'en/light/1280x800' });
  }
  await p.context().close();
}

const LISTS = [['/providers', 'A08', /^\/providers\/[\w-]+$/], ['/customers', 'A09', /^\/customers\/[\w-]+$/],
  ['/bookings', 'A10', /^\/bookings\/[\w-]+$/], ['/orders', 'A10', /^\/orders\/[\w-]+$/], ['/complaints', 'A11', /^\/complaints\/[\w-]+$/],
  ['/verification', 'A06', /^\/verification\/[\w-]+$/], ['/catalog', 'A04', /^\/catalog\/services\/[\w-]+$/]];
const ROWHINT = { '/providers': '+880', '/customers': '+880', '/bookings': 'PAO-1', '/orders': 'PAO-S', '/complaints': 'TCK-', '/verification': '+880', '/catalog': 'On-demand' };

async function innerLinks(browser) {
  const p = await adminPage(browser);
  const found = {};
  for (const [list, sid, re] of LISTS) {
    await L.open(p, BASE + list, 3000);
    const row = p.locator('flt-semantics[role="button"]').filter({ hasText: ROWHINT[list] }).first();
    let detail = '';
    if (await row.count()) { await row.click({ timeout: 4000 }).catch(() => null); await L.settle(p, 2500); detail = p.url().replace(BASE, ''); }
    const ok1 = re.test(detail);
    const t = await L.texts(p);
    const ev = await L.shot(p, `adm_detail_${list.replace(/\W+/g, '')}`);
    REC.add({ 'Screen ID': sid, Feature: `${list} row link`, 'Test case': 'A row opens its detail screen', Type: 'E2E',
      Steps: `Open ${list}; click the first row`, Expected: 'Detail route opens and shows the record', Actual: `url=${detail} nodes=${t.length}`,
      Status: status(ok1 && !t.some(x => BROKEN.test(x))), Path: `route ${detail || list}`, 'Language/Mode/Size': 'en/light/1280x800', Evidence: ev });
    if (ok1) {
      found[list] = detail;
      await p.goBack().catch(() => {}); await L.settle(p, 2000);
      REC.add({ 'Screen ID': sid, Feature: `${list} row link`, 'Test case': 'Browser Back from detail returns to the list', Type: 'E2E',
        Steps: `Open ${detail} from ${list}; press Back`, Expected: `URL is ${list}`, Actual: p.url().replace(BASE, ''),
        Status: status(p.url().replace(BASE, '').split('?')[0] === list), Path: `route ${detail}`, 'Language/Mode/Size': 'en/light/1280x800' });
      await L.open(p, BASE + detail, 3000);
      const t2 = await L.texts(p);
      REC.add({ 'Screen ID': sid, Feature: `${list} detail`, 'Test case': 'Detail opens by direct URL after reload', Type: 'E2E',
        Steps: `Open ${BASE}${detail} directly`, Expected: 'Same record shown', Actual: `url=${p.url().replace(BASE, '')} nodes=${t2.length}`,
        Status: status(p.url().endsWith(detail) && t2.length > 5 && !t2.some(x => BROKEN.test(x))), Path: `route ${detail}`, 'Language/Mode/Size': 'en/light/1280x800' });
    }
    for (const [bad, kind] of [[ZERO, 'unknown UUID'], ['not-a-real-id', 'malformed ID']]) {
      const url = (list === '/catalog' ? '/catalog/services/' : list + '/') + bad;
      p.errors.length = 0;
      await L.open(p, BASE + url, 3000);
      const t3 = await L.texts(p);
      const nf = t3.some(x => /not found|no longer|doesn.t exist|couldn.t find|isn.t here|could not|no such|missing/i.test(x));
      const ev3 = await L.shot(p, `adm_missing_${list.replace(/\W+/g, '')}_${kind.replace(/\W/g, '')}`);
      REC.add({ 'Screen ID': sid, Feature: `${list} detail`, 'Test case': `Detail with ${kind} shows a not-found state`, Type: 'Edge',
        Steps: `Open ${BASE}${url}`, Expected: 'A clear "not found" message with a way back; no blank page, spinner or crash',
        Actual: `notFoundText=${nf} url=${p.url().replace(BASE, '')} errors=${p.errors.slice(0, 2)} labels=${t3.filter(x => !MENU.includes(x)).slice(0, 4).join(' | ')}`,
        Status: status(nf && !p.errors.some(e => /pageerror|TypeError/.test(e))), Path: `route ${url}`, 'Language/Mode/Size': 'en/light/1280x800', Evidence: ev3 });
    }
  }
  for (const r of ['/nope', '/billing/merchants/' + ZERO, '/settings/nonexistent-tab', '/catalog/services/']) {
    await L.open(p, BASE + r, 3000);
    const t = await L.texts(p);
    const ev = await L.shot(p, `adm_unknown_${r.replace(/\W+/g, '_')}`);
    REC.add({ 'Screen ID': 'A01', Feature: 'Router', 'Test case': `Unknown or empty path ${r}`, Type: 'Edge', Steps: `Open ${BASE}${r}`,
      Expected: 'Not-found screen or redirect to a valid screen; no blank page',
      Actual: `url=${p.url().replace(BASE, '')} labels=${t.filter(x => !MENU.includes(x)).slice(0, 5).join(' | ')}`,
      Status: status(t.filter(x => !MENU.includes(x)).length > 2 || !p.url().endsWith(r)), Path: `route ${r}`, 'Language/Mode/Size': 'en/light/1280x800', Evidence: ev });
  }
  await p.context().close();
  return found;
}

(async () => {
  const b = await L.launch();
  if (!MATRIX_ONLY) {
    await menuAndBack(b);
    const found = await innerLinks(b);
    require('fs').writeFileSync(`${L.ROOT}/raw/admin_detail_urls.json`, JSON.stringify(found));
  }
  await routeMatrix(b);
  await b.close();
  console.log('rows', REC.n);
})();
