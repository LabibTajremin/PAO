// Admin web per role: the side menu shows only the role's screens, and a screen the
// role lacks is refused (denied page or redirect) when opened by URL.
const L = require('./lib.js');
const { adminPage, BASE } = require('./admin_login.js');

const REC = new L.Recorder('web_admin_roles', 'WROL', 'Admin');
// Screen IDs per route, as in Frontend/apps/admin/lib/app/routes.dart; payments has none
// there, so it follows its permission (billing:manage).
const ROUTE_SCREEN = {
  '/dashboard': 'A02', '/insights': 'A02', '/catalog': 'A03', '/catalog/banners': 'A03', '/catalog/home-layout': 'A03',
  '/catalog/illustrations': 'A03', '/catalog/licence-types': 'A03', '/settings/appearance/illustrations': 'A12',
  '/verification': 'A05', '/menu-photos': 'A05', '/level2': 'A07', '/providers': 'A08', '/customers': 'A09',
  '/bookings': 'A10', '/orders': 'A10', '/complaints': 'A11', '/settings': 'A12', '/settings/admins': 'A12',
  '/settings/roles': 'A12', '/settings/audit': 'A12', '/campaigns': 'A16', '/billing/payments': 'billing:manage',
};
const MENU_ROUTE = { Dashboard: '/dashboard', Insights: '/insights', Verification: '/verification', 'Level 2 sessions': '/level2',
  Catalog: '/catalog', Providers: '/providers', Customers: '/customers', Bookings: '/bookings', Complaints: '/complaints',
  Offers: '/campaigns', Payments: '/billing/payments', Settings: '/settings' };
const ROLES = {
  'super@pao.bd': ['super_admin', 'A01,A02,A03,A04,A05,A06,A07,A08,A09,A10,A11,A12,A16,billing:manage'],
  'support@pao.bd': ['support_agent', 'A01,A02,A08,A09,A10,A11,billing:manage'],
  'catalog@pao.bd': ['catalog_manager', 'A01,A02,A03,A04,A16'],
  'verifier@pao.bd': ['verifier', 'A01,A02,A05,A06,A07,A08'],
};

(async () => {
  const b = await L.launch();
  for (const [email, [role, allowedCsv]] of Object.entries(ROLES)) {
    const allowed = new Set(allowedCsv.split(','));
    const p = await adminPage(b, email);
    const t = await L.texts(p);
    const menu = Object.keys(MENU_ROUTE).filter(m => t.includes(m));
    for (const [item, route] of Object.entries(MENU_ROUTE)) {
      const should = allowed.has(ROUTE_SCREEN[route]);
      const shown = menu.includes(item);
      REC.add({ 'Screen ID': 'A01', Feature: `RBAC menu (${role})`, 'Test case': `Menu "${item}" ${should ? 'shown' : 'hidden'} for ${role}`, Type: 'E2E',
        Steps: `Sign in as ${email}; read the side menu`, Expected: should ? 'Shown' : 'Hidden', Actual: shown ? 'Shown' : 'Hidden',
        Status: shown === should ? 'Pass' : 'Fail', Path: `side menu → ${route}`, 'Language/Mode/Size': 'en/light/1280x800' });
    }
    for (const [route, screen] of Object.entries(ROUTE_SCREEN)) {
      p.errors.length = 0;
      await L.open(p, BASE + route, 3000);
      const url = p.url().replace(BASE, '');
      const tx = await L.texts(p);
      const denied = /\/denied|\/login/.test(url) || tx.some(x => /(don.t|do not) have (access|permission)|not allowed|no access|permission denied/i.test(x));
      const forbiddenCalls = p.errors.filter(e => /HTTP 5/.test(e));
      const should = allowed.has(screen);
      const ok = should ? !denied && url.startsWith(route) && !forbiddenCalls.length : denied;
      const ev = ok ? '' : await L.shot(p, `rol_${role}_${route.replace(/\W+/g, '_')}`);
      REC.add({ 'Screen ID': screen.startsWith('A') ? screen : 'A19', Feature: `RBAC route (${role})`,
        'Test case': `${role} ${should ? 'can open' : 'is refused'} ${route}`, Type: 'E2E', Steps: `Sign in as ${email}; open ${BASE}${route}`,
        Expected: should ? 'Screen opens' : 'Access-denied screen or redirect; no data shown',
        Actual: `url=${url} denied=${denied} labels=${tx.filter(x => !MENU_ROUTE[x]).slice(0, 3).join(' | ')}`,
        Status: ok ? 'Pass' : 'Fail', Path: `route ${route}`, 'Language/Mode/Size': 'en/light/1280x800', Evidence: ev });
    }
    await p.context().close();
  }
  // Signed out: every route goes to the sign-in screen.
  const anon = await L.newPage(b, { w: 1280, h: 800 });
  for (const route of Object.keys(ROUTE_SCREEN)) {
    await L.open(anon, BASE + route, 2500);
    const url = anon.url().replace(BASE, '');
    REC.add({ 'Screen ID': 'A01', Feature: 'Signed out', 'Test case': `Signed-out visit to ${route} goes to sign-in`, Type: 'E2E',
      Steps: `Fresh browser; open ${BASE}${route}`, Expected: '/login', Actual: url, Status: url.startsWith('/login') ? 'Pass' : 'Fail',
      Path: `route ${route}`, 'Language/Mode/Size': 'en/light/1280x800' });
  }
  await b.close();
  console.log('rows', REC.n);
})();
