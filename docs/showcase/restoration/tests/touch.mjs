// Phone, tablet and high-density screens, emulated in Chromium: tap a "Pick one to watch" button, wait for an answer, take a picture.
import { createRequire } from 'module'; import path from 'path';
const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
process.env.PLAYWRIGHT_BROWSERS_PATH ||= root + '/.home/.cache/ms-playwright';
const pw = createRequire(root + '/toolchain/pw/')('playwright');
const b = await pw.chromium.launch();
for (const [name, o] of Object.entries({
  phone: { viewport: { width: 390, height: 844 }, deviceScaleFactor: 3, hasTouch: true, isMobile: true },
  tablet: { viewport: { width: 1180, height: 820 }, deviceScaleFactor: 2, hasTouch: true, isMobile: true },
  laptop: { viewport: { width: 1440, height: 810 } }, big: { viewport: { width: 1900, height: 1140 }, screen: { width: 1900, height: 1140 } },
  hidpi: { viewport: { width: 1512, height: 860 }, deviceScaleFactor: 2 } })) {
  const p = await (await b.newContext(o)).newPage(), errs = []; p.on('pageerror', e => errs.push('' + e));
  await p.goto('file://' + root + '/dist/metacat.html'); await p.waitForSelector('body[data-ready]', { state: 'attached' });
  await p.screenshot({ path: `${root}/build/touch-${name}-0.png`, scale: 'css' });
  const press = s => o.hasTouch ? p.tap(s) : p.click(s);
  await press('[data-try="abc abd xyz"]'); await p.waitForTimeout(1500);
  const running = await p.locator('.tk-entry').isDisabled();
  await press('.tk-button:text-is("Stop")'); await p.waitForTimeout(1200); const stopped = !await p.locator('.tk-entry').isDisabled();
  await p.screenshot({ path: `${root}/build/touch-${name}-1.png`, scale: 'css' });
  const off = await p.evaluate(() => { const d = document.getElementById("b-about").getBoundingClientRect(); return Tk.tops().map(t => t.el).filter(e => { const r = e.getBoundingClientRect(); return r.width && (r.right > innerWidth + 2 || r.bottom > d.top + 2); }).map(e => { const r = e.getBoundingClientRect(); return [e.dataset.title, r.right | 0, r.bottom | 0, innerWidth, d.top | 0]; }).join(" / "); });
  console.log(name, '| starts by tap:', running, '| Stop works:', stopped, '| windows partly off screen:', off, '| page errors:', errs.length, errs.join(';').slice(0, 200));
}
await b.close();
