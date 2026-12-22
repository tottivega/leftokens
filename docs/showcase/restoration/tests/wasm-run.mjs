// Runs a job file inside the WebAssembly build under Node, headless.
//   node tests/wasm-run.mjs tests/jobs-all.ss out-prefix
import fs from 'fs'; import path from 'path'; import { createRequire } from 'module';
const root = path.resolve(path.dirname(new URL(import.meta.url).pathname), '..');
const require = createRequire(import.meta.url);
const Chez = require(root + '/build/chez.js');
const [jobs, out] = process.argv.slice(2);
let done = false;
const M = await Chez({
  print: s => { if (s === 'HEADLESS-DONE') done = true; else if (!/^Type \(go\)/.test(s)) console.log(s); },
  hostSend() {}, hostAsk() { return ''; },
});
for (const b of ['petite.boot', 'metacat.boot']) M.FS.writeFile('/' + b, fs.readFileSync(`${root}/build/chunked/${b}`));
let t = Date.now(); M._mc_boot(); console.log('boot ms', Date.now() - t);
M.FS.mkdir('/tests'); M.FS.mkdir('/out');
M.FS.writeFile('/tests/trace-driver.ss', fs.readFileSync(root + '/tests/trace-driver.ss'));
M.FS.writeFile('/jobs.ss', '(define *drv-root* "/")(define *drv-out* "/out/w")\n(define exit (lambda x (void)))\n' + fs.readFileSync(jobs, 'utf8'));
const ev = s => M.ccall('mc_event', null, ['string'], [s]);
ev('headless\x1f/jobs.ss');
while (!done) { const w = M._mc_pump(200); if (w < 0) break; if (w > 0) await new Promise(r => setTimeout(r, w)); }
fs.mkdirSync(path.dirname(out), { recursive: true });
for (const f of M.FS.readdir('/out')) if (f[0] !== '.') fs.writeFileSync(out + f.slice(1), M.FS.readFile('/out/' + f));
console.log(fs.readFileSync(out + '.summary', 'utf8'));
