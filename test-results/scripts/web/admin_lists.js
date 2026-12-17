// Admin web lists: every search box, filter menu, tab, date range and "Load more",
// with empty, no-match, Bangla, special-character, very long and combined inputs.
const L = require('./lib.js');
const { adminPage, BASE } = require('./admin_login.js');

const REC = new L.Recorder('web_admin_lists', 'WLST', 'Admin');
const BROKEN = /something went wrong|unexpected error|exception|TypeError/i;
const LISTS = [
  { route: '/providers', sid: 'A08', row: '+880', input: 'Search providers', filters: ['Status', 'Level'], toggles: ['Flagged for review'], bn: 'রহিম', match: 'Rahim' },
  { route: '/customers', sid: 'A09', row: '+880', input: 'Search customers', filters: ['Status'], bn: 'নুসরাত', match: 'Nusrat' },
  { route: '/bookings', sid: 'A10', row: 'PAO-1', input: 'Filter by area', filters: ['Status'], date: 'Any date', bn: 'বনানী', match: 'Banani' },
  { route: '/complaints', sid: 'A11', row: 'TCK-', filters: ['Status'], toggles: ['Assigned to me'] },
  { route: '/orders', sid: 'A10', row: 'PAO-S', tabs: ['All', 'Requested', 'Active', 'Paused', 'Finished', 'Declined', 'Cancelled'] },
  { route: '/verification', sid: 'A05', row: '+880', input: 'Search partner', bn: 'রহিম', match: 'Rahim' },
  { route: '/menu-photos', sid: 'A14', row: '·', tabs: ['Pending', 'Approved', 'Not approved'] },
  { route: '/billing/payments', sid: 'A19', row: '৳', input: 'Merchant phone', filters: ['Year', 'Status'], tabs: ['All'], phone: true },
  { route: '/level2', sid: 'A07', row: 'PAO', filters: [] },
  { route: '/settings/audit', sid: 'A12', row: '2026', inputs: ['Actor ID', 'Action, e.g.', 'Subject ID'], date: 'Any date', apply: true },
  { route: '/catalog/illustrations', sid: 'A20', row: 'Change', input: '' },
];
const TERMS = [['', 'empty search'], ['zzqx-no-such-thing', 'no match'], ['%', 'percent sign'], ['_', 'underscore'],
  ["'", 'single quote'], ['"', 'double quote'], ['x'.repeat(300), '300-character text']];

async function rows(p, hint) {
  return p.locator('flt-semantics[role="button"]').filter({ hasText: hint }).count();
}
async function rowTexts(p, hint) {
  return p.locator('flt-semantics[role="button"]').filter({ hasText: hint }).allTextContents();
}
async function emptyState(p) { return L.has(p, /^No .*(match|here|yet|found)|nothing/i); }
function add(cfg, r) {
  return REC.add({ 'Screen ID': cfg.sid, Feature: `${cfg.route} list`, 'Language/Mode/Size': 'en/light/1280x800', Path: `route ${cfg.route}`, ...r });
}

async function search(p, cfg, sel, value) {
  const box = sel ? p.locator(`input[aria-label*="${sel}"], input[placeholder*="${sel}"]`).first() : p.locator('input').first();
  const box2 = (await box.count()) ? box : p.locator('input').first();
  await L.typeInto(p, box2, value);
  await p.keyboard.press('Enter');
  await L.settle(p, 2200);
}

async function pickOption(p, filter, option) {
  const btn = p.locator('flt-semantics[role="button"]').filter({ hasText: new RegExp(`^${filter}`) }).first();
  if (!(await btn.count())) return null;
  await btn.click({ timeout: 3000 }).catch(() => null); await L.settle(p, 900);
  const items = p.locator('flt-semantics[role="menuitemcheckbox"], flt-semantics[role="menuitem"], flt-semantics[role="option"], flt-semantics[role="menuitemradio"]');
  const labels = (await items.allTextContents()).map(s => s.trim());
  if (option === undefined) { await p.keyboard.press('Escape'); await L.settle(p, 600); return labels; }
  const it = items.filter({ hasText: new RegExp(`^${option}$`) }).first();
  if (await it.count()) await it.click({ timeout: 3000 }).catch(() => null); else await p.keyboard.press('Escape');
  await L.settle(p, 2000);
  return labels;
}

async function searchTests(p, cfg) {
  const sels = cfg.inputs || (cfg.input !== undefined ? [cfg.input] : []);
  for (const sel of sels) {
    await L.open(p, BASE + cfg.route, 3000);
    const base = await rows(p, cfg.row);
    const cases = [...TERMS];
    if (cfg.bn) cases.push([cfg.bn, 'Bangla text']);
    if (cfg.match) cases.push([cfg.match, 'matching English text']);
    if (cfg.phone) cases.push(['01712345678', 'local phone'], ['+8801712345678', 'E.164 phone'], ['abc', 'letters in phone box']);
    for (const [v, kind] of cases) {
      p.errors.length = 0;
      await search(p, cfg, sel, v);
      const n = await rows(p, cfg.row);
      const empty = await emptyState(p);
      const broken = (await L.texts(p)).some(x => BROKEN.test(x)) || p.errors.length > 0;
      let ok = !broken; let exp = 'No error; list filters';
      if (kind === 'no match' || kind === '300-character text') { ok = ok && n === 0 && empty; exp = 'Zero rows and an empty-state message'; }
      if (['percent sign', 'underscore'].includes(kind)) { ok = ok && (n === 0 || n < base); exp = 'Treated as a literal character, not a wildcard (not every row)'; }
      if (kind === 'empty search') { ok = ok && n === base; exp = 'Same rows as with no search'; }
      if (kind === 'Bangla text' || kind === 'matching English text') {
        const tx = await rowTexts(p, cfg.row);
        ok = ok && tx.length > 0 && tx.every(t => t.includes(v));
        exp = `Only rows containing "${v}"`;
      }
      const ev = broken || !ok ? await L.shot(p, `lst_${cfg.route.replace(/\W+/g, '')}_${sel.replace(/\W+/g, '').slice(0, 10)}_${kind.replace(/\W+/g, '')}`) : '';
      add(cfg, { Feature: `${cfg.route} search "${sel || 'box'}"`, 'Test case': `Search: ${kind}`, Type: 'Edge',
        Steps: `Open ${cfg.route}; type into "${sel || 'search'}"; press Enter`, 'Test data': v.length > 40 ? `${v.slice(0, 10)}… (${v.length} chars)` : v,
        Expected: exp, Actual: `rows=${n} (was ${base}) emptyState=${empty} errors=${p.errors.slice(0, 2)}`, Status: ok ? 'Pass' : 'Fail', Evidence: ev });
    }
    await search(p, cfg, sel, '');
  }
}

async function filterTests(p, cfg) {
  for (const f of cfg.filters || []) {
    await L.open(p, BASE + cfg.route, 3000);
    const base = await rows(p, cfg.row);
    const opts = await pickOption(p, f);
    add(cfg, { Feature: `${cfg.route} filter ${f}`, 'Test case': `Filter "${f}" opens its options`, Type: 'E2E', Steps: `Click "${f}"`,
      Expected: 'A menu of options', Actual: `options=${(opts || []).join(', ')}`, Status: opts && opts.length > 1 ? 'Pass' : 'Fail' });
    for (const o of opts || []) {
      p.errors.length = 0;
      await pickOption(p, f, o);
      const n = await rows(p, cfg.row);
      const tx = await rowTexts(p, cfg.row);
      const label = await p.locator('flt-semantics[role="button"]').filter({ hasText: new RegExp(`^${f}`) }).first().textContent().catch(() => '');
      const matches = o === 'Any' || o === 'All' || f === 'Year' || n === 0 || tx.every(t => t.includes(o) || (f === 'Level' && t.includes(o.split(' ')[0])));
      const ok = !p.errors.length && matches && (label || '').includes(o);
      add(cfg, { Feature: `${cfg.route} filter ${f}`, 'Test case': `Filter ${f} = ${o}`, Type: 'E2E', Steps: `Open ${cfg.route}; ${f} → ${o}`,
        Expected: `Button shows "${o}"; every row matches it`, Actual: `rows=${n} (all ${base}) label="${(label || '').replace(/\n/g, ' ')}" rowsMatch=${matches} errors=${p.errors.slice(0, 1)}`,
        Status: ok ? 'Pass' : 'Fail', Evidence: ok ? '' : await L.shot(p, `lst_${cfg.route.replace(/\W+/g, '')}_${f}_${o.replace(/\W+/g, '')}`) });
    }
    if (opts && opts.length > 1) {
      await pickOption(p, f, opts[0]);
      const n = await rows(p, cfg.row);
      add(cfg, { Feature: `${cfg.route} filter ${f}`, 'Test case': `Clearing filter ${f} (${opts[0]}) restores the list`, Type: 'E2E',
        Steps: `Pick another option, then "${opts[0]}"`, Expected: `Same rows as at start (${base})`, Actual: `rows=${n}`, Status: n === base ? 'Pass' : 'Fail' });
    }
  }
  if ((cfg.filters || []).length && cfg.input !== undefined && cfg.match) {
    await L.open(p, BASE + cfg.route, 3000);
    const f = cfg.filters[0]; const opts = await pickOption(p, f);
    const o = (opts || []).find(x => x !== 'Any' && x !== 'All');
    if (o) {
      await pickOption(p, f, o); await search(p, cfg, cfg.input, cfg.match);
      const tx = await rowTexts(p, cfg.row);
      const ok = tx.every(t => t.includes(o) && t.includes(cfg.match));
      add(cfg, { Feature: `${cfg.route} combined`, 'Test case': `Search + ${f} filter together`, Type: 'Edge', Steps: `${f} → ${o}; search "${cfg.match}"`,
        Expected: 'Rows satisfy both', Actual: `rows=${tx.length} bothMatch=${ok}`, Status: ok ? 'Pass' : 'Fail' });
    }
  }
}

async function toggleAndTabs(p, cfg) {
  for (const t of [...(cfg.toggles || []), ...(cfg.tabs || [])]) {
    await L.open(p, BASE + cfg.route, 3000);
    p.errors.length = 0;
    const base = await rows(p, cfg.row);
    const btn = p.locator('flt-semantics[role="button"], flt-semantics[role="tab"], flt-semantics[role="checkbox"]').filter({ hasText: new RegExp(`^${t}$`) }).first();
    const has = await btn.count();
    if (has) { await btn.click({ timeout: 3000 }).catch(() => null); await L.settle(p, 2000); }
    const n = await rows(p, cfg.row);
    const tx = await rowTexts(p, cfg.row);
    const matches = !cfg.tabs || !cfg.tabs.includes(t) || ['All', 'Pending'].includes(t) || n === 0 || cfg.route !== '/orders' || tx.every(x => x.includes(t));
    const empty = await emptyState(p);
    add(cfg, { Feature: `${cfg.route} tab/toggle`, 'Test case': `"${t}" narrows the list`, Type: 'E2E', Steps: `Open ${cfg.route}; click "${t}"`,
      Expected: 'List updates, rows match, empty state when none', Actual: `found=${!!has} rows=${n} (was ${base}) rowsMatch=${matches} emptyState=${empty}`,
      Status: has && matches && !p.errors.length && (n > 0 || empty) ? 'Pass' : 'Fail',
      Evidence: await L.shot(p, `lst_${cfg.route.replace(/\W+/g, '')}_tab_${t.replace(/\W+/g, '')}`) });
  }
}

async function dateTests(p, cfg) {
  if (!cfg.date) return;
  const cases = [['12/01/2026', '12/31/2026', 'valid range', true], ['12/31/2026', '12/01/2026', 'end before start', false],
    ['02/29/2025', '03/01/2025', 'impossible date 29 Feb 2025', false], ['01/01/2000', '12/31/2099', 'widest range', true],
    ['12/16/2026', '12/16/2026', 'single day', true]];
  for (const [s, e, kind, valid] of cases) {
    await L.open(p, BASE + cfg.route, 3000);
    p.errors.length = 0;
    const btn = p.locator('flt-semantics[role="button"]').filter({ hasText: cfg.date }).first();
    await btn.click({ timeout: 3000 }).catch(() => null); await L.settle(p, 1000);
    await L.fill(p, (await p.locator('input').count()) - 2, s);
    await L.fill(p, (await p.locator('input').count()) - 1, e);
    await L.click(p, 'OK', { exact: true }); await L.settle(p, 1500);
    if (cfg.apply) await L.click(p, 'Apply', { exact: true });
    const t = await L.texts(p);
    const dialogOpen = await p.locator('flt-semantics[role="dialog"]').count();
    const invalidMsg = t.some(x => /invalid|out of range|before/i.test(x));
    const ok = !p.errors.length && (valid ? !dialogOpen : (dialogOpen || invalidMsg));
    add(cfg, { Feature: `${cfg.route} date range`, 'Test case': `Date range: ${kind}`, Type: 'Edge', Steps: `Click "${cfg.date}"; type ${s} – ${e}; OK`,
      'Test data': `${s} – ${e}`, Expected: valid ? 'Range applied, list refreshes' : 'Rejected with a message; nothing applied',
      Actual: `dialogStillOpen=${dialogOpen} invalidMsg=${invalidMsg} errors=${p.errors.slice(0, 2)}`, Status: ok ? 'Pass' : 'Fail',
      Evidence: ok ? '' : await L.shot(p, `lst_${cfg.route.replace(/\W+/g, '')}_date_${kind.replace(/\W+/g, '')}`) });
    await p.keyboard.press('Escape');
  }
}

async function pagingTests(p, cfg) {
  await L.open(p, BASE + cfg.route, 3000);
  const f = (cfg.filters || [])[0];
  let chosen = null;
  if (f) { const opts = await pickOption(p, f); chosen = (opts || []).find(x => !['Any', 'All'].includes(x) && f !== 'Year'); if (chosen) await pickOption(p, f, chosen); }
  const before = await rows(p, cfg.row);
  await p.mouse.move(700, 500); await p.mouse.wheel(0, 30000); await L.settle(p, 1200);
  const more = p.locator('flt-semantics[role="button"]').filter({ hasText: /^Load more$/ });
  const hasMore = await more.count();
  if (!hasMore) {
    add(cfg, { Feature: `${cfg.route} paging`, 'Test case': 'Pagination control', Type: 'E2E', Steps: 'Scroll to the end', Expected: '"Load more" only when more rows exist',
      Actual: `no "Load more"; rows=${before}`, Status: 'Pass' });
    return;
  }
  await more.first().click({ timeout: 3000 }).catch(() => null); await L.settle(p, 2500);
  const after = await rows(p, cfg.row);
  const tx = await rowTexts(p, cfg.row);
  const kept = !chosen || tx.every(t => t.includes(chosen));
  const label = f ? await p.locator('flt-semantics[role="button"]').filter({ hasText: new RegExp(`^${f}`) }).first().textContent().catch(() => '') : '';
  add(cfg, { Feature: `${cfg.route} paging`, 'Test case': `"Load more" adds rows${chosen ? ` and keeps ${f}=${chosen}` : ''}`, Type: 'E2E',
    Steps: `${chosen ? `${f} → ${chosen}; ` : ''}scroll; click "Load more"`, Expected: 'More rows; filter still applied',
    Actual: `rows ${before} → ${after}; filterKept=${kept} label="${(label || '').replace(/\n/g, ' ')}"`, Status: after > before && kept ? 'Pass' : 'Fail' });
}

(async () => {
  const b = await L.launch();
  const p = await adminPage(b);
  for (const cfg of LISTS) {
    for (const fn of [searchTests, filterTests, toggleAndTabs, dateTests, pagingTests]) {
      try { await fn(p, cfg); } catch (e) {
        add(cfg, { 'Test case': `${fn.name} ran to the end`, Type: 'E2E', Expected: 'No harness error', Actual: String(e).slice(0, 200), Status: 'Blocked' });
      }
    }
  }
  await b.close();
  console.log('rows', REC.n);
})();
