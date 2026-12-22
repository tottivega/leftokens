// Saves each window's canvas at the end of thesis Run 1, at full size, for tests/pixels.py
import { createRequire } from 'module'; import path from 'path'; import fs from 'fs';
const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
process.env.PLAYWRIGHT_BROWSERS_PATH ||= root + '/.home/.cache/ms-playwright';
const { chromium } = createRequire(root + '/toolchain/pw/')('playwright');
const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1920, height: 1200 }, screen: { width: 1920, height: 1200 } });
await p.goto('file://' + root + '/dist/metacat.html#quiet,scale=100'); await p.waitForSelector('body[data-ready]', { state: 'attached' });
await p.fill('.tk-entry', 'abc abd mrrjjj mrrjjjj 1092119323'); await p.press('.tk-entry', 'Enter'); await p.waitForTimeout(800);
await p.locator('.tk-scale').fill('100'); await p.press('.tk-entry', 'Enter'); await p.waitForTimeout(1000);
await p.waitForFunction(() => !document.querySelector('.tk-entry').disabled, null, { timeout: 60000 }); await p.waitForTimeout(1500);
fs.mkdirSync(root + '/build/px', { recursive: true });
for (const t of ['Workspace', 'Slipnet', 'Coderack', 'Vertical Themes', 'Top Themes', 'Bottom Themes', 'Temporal Trace', 'Commentary', 'Episodic Memory']) {
  const u = await p.evaluate(t => Tk.findCanvas(Tk.tops().find(w => w.props.title === t)).cv.toDataURL(), t);
  fs.writeFileSync(`${root}/build/px/${t}.png`, Buffer.from(u.split(',')[1], 'base64'));
}
await b.close();
