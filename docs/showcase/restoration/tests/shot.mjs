// node tests/shot.mjs out.png WxH hash [script.mjs-like steps as JSON]
// Opens dist/metacat.html from file:// exactly as a double-click would, plays steps, takes a picture.
import { createRequire } from 'module'; import path from 'path';
const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
process.env.PLAYWRIGHT_BROWSERS_PATH ||= root + '/.home/.cache/ms-playwright';
const { chromium } = createRequire(root + '/toolchain/pw/')('playwright');
const [out, size = '1840x1130', hash = 'quiet', steps = '[]'] = process.argv.slice(2);
const [width, height] = size.split('x').map(Number);
const b = await chromium.launch(), p = await b.newPage({ viewport: { width, height } });
const errs = [], reqs = []; p.on('console', m => m.type() === 'error' && errs.push(m.text())); p.on('pageerror', e => errs.push('' + e));
p.on('request', r => { if (!/^(file|data|blob):/.test(r.url())) reqs.push(r.url()); });
const t0 = Date.now(); await p.goto('file://' + root + '/dist/metacat.html#' + hash);
await p.waitForSelector('body[data-ready]', { state: "attached", timeout: 30000 }).catch(e => errs.push("NOT READY")); console.log("ready after", Date.now() - t0, 'ms');
for (const [op, a, c] of JSON.parse(steps)) {
  if (op === 'type') { await p.fill('.tk-entry', a); await p.press('.tk-entry', 'Enter'); }
  if (op === 'wait') await p.waitForTimeout(a);
  if (op === 'eval') await p.evaluate(s => MetacatDebug.event('eval\x1f\x1f' + s), a);
  if (op === 'click') await p.click(a, { timeout: 5000 });
  if (op === 'hover') await p.hover(a);
  if (op === 'xy') await p.mouse.click(a, c);
  if (op === 'js') console.log(JSON.stringify(await p.evaluate(a)));
  if (op === 'until') await p.waitForFunction(a, null, { timeout: 120000 });
  if (op === 'shot') await p.screenshot({ path: a });
}
await p.screenshot({ path: out });
console.log('repl:', (await p.textContent('#replout')).slice(-400)); console.log('errors:', errs, 'network requests:', reqs);
await b.close();
