// End-to-end test of dist/metacat.html in a real browser, opened from file:// with networking off.
// Works through the features described in Metacat's own help.txt.   node tests/e2e.mjs [chromium|firefox|webkit]
import { createRequire } from 'module'; import path from 'path'; import fs from 'fs';
const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
process.env.PLAYWRIGHT_BROWSERS_PATH ||= root + '/.home/.cache/ms-playwright';
const pw = createRequire(root + '/toolchain/pw/')('playwright');
const which = process.argv[2] || 'chromium';
const b = await pw[which].launch(), ctx = await b.newContext({ viewport: { width: 1900, height: 1140 }, screen: { width: 1900, height: 1140 }, acceptDownloads: true, offline: true });
const p = await ctx.newPage(), errs = []; p.on('pageerror', e => errs.push('' + e)); p.on('console', m => m.type() === 'error' && errs.push(m.text()));
let n = 0, bad = 0; const ok = (name, v, extra = '') => { n++; if (!v) bad++; console.log(v ? 'ok  ' : 'FAIL', name, extra); };
const pic = f => p.screenshot({ path: `${root}/build/e2e-${f}.png` });
const text = t => p.evaluate(t => { const w = Tk.tops().find(w => w.props.title === t), c = Tk.findCanvas(w); return c.items.filter(i => !i.dead && i.type === 'text' && i.tag !== 'eraser' && i.state !== 'hidden').map(i => i.text).join('|'); }, t);
const value = e => p.evaluate(e => new Promise(r => { const o = document.getElementById('replout'), k = o.textContent.length; MetacatDebug.event('eval\x1f\x1f' + e); setTimeout(() => r(o.textContent.slice(k).trim()), 700); }), e);
const click = (win, fx, fy, opt = {}) => p.evaluate(([w]) => { const t = Tk.tops().find(x => x.props.title === w); Tk.raise(t); const r = Tk.findCanvas(t).cv.getBoundingClientRect(); return [r.left, r.top, r.width, r.height]; }, [win]).then(r => p.mouse.click(r[0] + (fx <= 1 ? fx * r[2] : fx), r[1] + (fy <= 1 ? fy * r[3] : fy), opt));
const idle = () => p.waitForFunction(() => !document.querySelector('.tk-entry').disabled, null, { timeout: 180000 });
const menu = async (...path) => { await p.click(`.tk-mb:text-is("${path[0]}")`); for (const s of path.slice(1)) await p.locator('.tk-menu .tk-mi', { hasText: s }).first().click(); };
const status = () => p.textContent('#status');

const t0 = Date.now(); await p.goto('file://' + root + '/dist/metacat.html');
await p.waitForSelector('body[data-ready]', { state: 'attached', timeout: 60000 });
ok('starts from file:// with no network', true, `${Date.now() - t0} ms`);
ok('the About panel greets', await p.isVisible('#about')); await pic('about');
await p.click('#about .tk-close');

await p.fill('.tk-entry', 'abc abd xyz 3852097033'); await p.press('.tk-entry', 'Enter'); await p.waitForTimeout(600);
ok('typing a problem loads it', /x\|y\|z/.test(await text('Workspace')));
await p.locator('.tk-scale').fill('100');
await p.press('.tk-entry', 'Enter'); await p.waitForTimeout(400);
ok('Return again runs it', await p.locator('.tk-entry').isDisabled());
await p.click('.tk-button:text-is("Stop")'); await idle(); const c1 = +await value('*codelet-count*');
ok('Stop stops', c1 > 0, c1);
await p.click('.tk-button:text-is("Step")'); await p.waitForTimeout(1200); const c2 = +await value('*codelet-count*');
ok('Step advances exactly one codelet', c2 === c1 + 1, `${c1} -> ${c2}`);
await click('Workspace', .5, .9); await p.waitForTimeout(1200); ok('clicking the Workspace steps again', +await value('*codelet-count*') === c1 + 2);

await menu('Options', 'Set breakpoint'); await p.waitForTimeout(400);
await p.locator('.tk-win .tk-entry').nth(1).fill('600'); await p.locator('.tk-win .tk-entry').nth(1).press('Enter'); await p.waitForTimeout(300);
await p.click('.tk-button:text-is("Go")'); await p.waitForTimeout(300); await idle();
ok('breakpoint at 600 stops there', +await value('*codelet-count*') === 600);
await menu('Options', 'Clear breakpoint');
await p.click('.tk-button:text-is("Go")'); await p.waitForTimeout(300); await idle();
const a1 = await text('Episodic Memory'); ok('finds an answer to abc:abd::xyz:?', /abc -> abd, xyz ->/.test(a1), a1); await pic('answer');
await p.click('.tk-button:text-is("Go")'); await p.waitForTimeout(300); await idle();
await p.click('.tk-button:text-is("Go")'); await p.waitForTimeout(300); await idle();
const a3 = await text('Episodic Memory'); ok('Go looks for more answers', a3.split('|').length > a1.split('|').length, a3);
ok('thesis run 7: the answer wyz is remembered', /wyz/.test(a3), 'stopped at ' + await value('*codelet-count*'));

// compare two answers
const icon = i => p.evaluate(i => { const c = Tk.findCanvas(Tk.tops().find(w => w.props.title === 'Episodic Memory')); const t = c.items.filter(x => !x.dead && x.type === 'text' && /->/.test(x.text) && !/SNAG/.test(x.text))[i]; return [t.x0 + t.w / 2 - c.sx, t.base - 4 - c.sy]; }, i);
const before = await text('Commentary');
await click('Episodic Memory', ...await icon(0)); await p.waitForTimeout(1500); await pic('memory1');
await click('Episodic Memory', ...await icon(1)); await p.waitForTimeout(4000);
const said = (await text('Commentary')).slice(before.length); ok('compares two remembered answers in English', said.length > 150, JSON.stringify(said.slice(0, 400))); await pic('compare');
await click('Workspace', .5, .9); await p.waitForTimeout(800);
// temporal trace
await click('Temporal Trace', 55, 35); await p.waitForTimeout(800); ok('clicking a Temporal Trace event displays it', (await value('*display-mode?*')) === '#t'); await pic('trace');
await click('Temporal Trace', 55, 35); await p.waitForTimeout(800); ok('clicking it again restores', (await value('*display-mode?*')) === '#f');

// save commentary
const [d] = await Promise.all([p.waitForEvent('download', { timeout: 8000 }), menu('Options', 'Save commentary')]);
const f = await d.path(); ok('commentary saves to a file', fs.statSync(f).size > 200, d.suggestedFilename() + ' ' + fs.statSync(f).size + ' bytes');
await menu('Options', 'Eliza mode'); await p.waitForTimeout(1500); ok('Eliza mode off rewrites the commentary', /Beginning run|Found the answer/.test(await text('Commentary'))); await menu('Options', 'Eliza mode');

// clamp theme pattern
await menu('Options', 'Clamp theme pattern'); await p.waitForTimeout(1200); ok('theme-clamping dialog opens', await p.isVisible('.tk-button:text-is("Clamp Themes")')); await pic('clamp');
await click('Vertical Themes', .5, .5); await p.waitForTimeout(700); await click('Vertical Themes', .25, .2); await p.waitForTimeout(700);
await p.click('.tk-button:text-is("Clamp Themes")'); await p.waitForTimeout(1200);
ok('dialog closes, input mode returns', !await p.locator('.tk-button:text-is("Clamp Themes")').count() && !await p.locator('.tk-entry').first().isDisabled());
await menu('Options', 'Undo last clamp');

// windows
await menu('Windows', 'Hide Slipnet'); await p.waitForTimeout(300); ok('Windows menu hides', !await p.isVisible('[data-title=Slipnet]'));
await menu('Windows', 'Show Slipnet'); await p.waitForTimeout(300); ok('Windows menu shows', await p.isVisible('[data-title=Slipnet]'));
await p.click('[data-title="Coderack"] .tk-close'); await p.waitForTimeout(300); ok('closing a window hides it', !await p.isVisible('[data-title=Coderack]')); await menu('Windows', 'Show Coderack');
const size = () => p.evaluate(() => { const c = Tk.findCanvas(Tk.tops().find(w => w.props.title === 'Workspace')); return [c.vw, c.vh]; });
const s0 = await size(), g = await p.locator('[data-title=Workspace] .tk-grip').boundingBox();
await p.evaluate(() => Tk.raise(Tk.tops().find(w => w.props.title === 'Workspace')));
await p.mouse.move(g.x + 8, g.y + 8); await p.mouse.down(); await p.mouse.move(g.x - 200, g.y - 150, { steps: 6 }); await p.mouse.up(); await p.waitForTimeout(1500);
const s1 = await size(); ok('resizing keeps the aspect ratio and redraws', Math.abs(s1[0] / s1[1] - s0[0] / s0[1]) < .02 && s1[0] < s0[0] - 100, `${s0} -> ${s1}`); await pic('resized');
await menu('Windows', 'Show EEG'); await p.waitForTimeout(500); ok('EEG window shows', await p.isVisible('[data-title=EEG]')); await pic('eeg');
await p.click('.tk-mb:text-is("Help")'); await p.waitForTimeout(600); ok('Help shows the original help.txt', /INSTRUCTIONS FOR RUNNING METACAT/.test(await p.textContent('.tk-text'))); await pic('help');
await p.click('[data-title=Help] .tk-close');

// demo + memory + repl
await menu('Clear Memory'); await p.waitForTimeout(400); await p.click('.tk-button:text-is("Yes")'); await p.waitForTimeout(500);
ok('Clear Memory empties the Episodic Memory', !/->/.test(await text('Episodic Memory')));
await menu('Demos', 'Run 2'); await p.waitForTimeout(1200); await p.locator('.tk-scale').fill('100'); await p.click('.tk-button:text-is("Go")'); await p.waitForTimeout(400); await idle();
ok('demo Run 2 justifies mrrkkk at step 1747 (dissertation p. 211ff)', +await value('*codelet-count*') === 1747, await value('*codelet-count*')); await pic('run2');
ok('Scheme prompt evaluates', (await value('(+ 1 2)')) === '3'); ok('Scheme prompt survives errors', /not bound/.test(await value('(nosuchthing)')) && (await value('(* 6 7)')) === '42');
await p.fill('.tk-entry', 'abc !@#'); await p.press('.tk-entry', 'Enter'); await p.waitForTimeout(200); ok('bad input is refused politely', /Invalid input/.test(await p.textContent('[data-title="Metacat Control Panel"]')));
ok('no page errors', errs.length === 0, errs.join(' ; ').slice(0, 600));
console.log(`${which}: ${n - bad}/${n} passed`); await b.close(); process.exit(bad ? 1 : 0);
