// What a user sees when Metacat trips over its own snag bug (docs/NOTES.md), and whether they can carry on.
import { createRequire } from 'module'; import path from 'path';
const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
process.env.PLAYWRIGHT_BROWSERS_PATH ||= root + '/.home/.cache/ms-playwright';
const pw = createRequire(root + '/toolchain/pw/')('playwright');
const b = await pw.chromium.launch(), p = await (await b.newContext({ viewport: { width: 1900, height: 1140 } })).newPage();
await p.goto('file://' + root + '/dist/metacat.html#quiet'); await p.waitForSelector('body[data-ready]', { state: 'attached' });
const st = async l => console.log(l, '| status:', await p.textContent('#status'), '| entry disabled:', await p.locator('.tk-entry').isDisabled(),
  '| buttons:', (await p.locator('[data-title="Metacat Control Panel"] .tk-button').allTextContents()).join(','),
  '| repl:', (await p.textContent('#replout')).slice(-160).replace(/\n/g, '~'), '| repl open:', await p.isVisible('#repl'));
await p.fill('.tk-entry', process.argv[2] || 'mno nno accccc 280073561'); await p.press('.tk-entry', 'Enter'); await p.waitForTimeout(600);
await p.locator('.tk-scale').fill('100'); await p.press('.tk-entry', 'Enter');
await p.waitForFunction(() => /Ooops/.test(document.getElementById('replout').textContent), null, { timeout: 120000 }).catch(() => console.log('no halt seen'));
await p.waitForTimeout(1500); await st('after halt'); await p.screenshot({ path: root + '/build/halt.png' });
const e = p.locator('.tk-entry');
await p.click('#b-carry'); await p.waitForTimeout(1000); await st('after Carry on');
if (!await e.isDisabled()) { await e.fill('abc abd ijk 1'); await e.press('Enter'); await p.waitForTimeout(800); await e.press('Enter'); await p.waitForTimeout(6000); await st('after new problem'); }
await b.close();
