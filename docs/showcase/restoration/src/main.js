// main.js -- unpacks and starts everything, and gives Scheme its slices of time.
// Part of the 2026 browser restoration of Metacat.  GPL v2 or later.
'use strict';
(async () => {
  const $ = id => document.getElementById(id);
  const fail = m => { $('loading').style.display = 'flex'; $('loading').textContent = m; };
  if (!window.WebAssembly || !window.DecompressionStream) return fail('This browser is too old to run Metacat. Any browser from 2023 or later will do.');
  const unpack = async b64 => {
    const bytes = Uint8Array.from(atob(b64), c => c.charCodeAt(0));
    return new Uint8Array(await new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer());
  };
  const say = s => { if (/^Ooops: bad message/.test(s)) halted(); const o = $('replout'); o.append(s + '\n'); while (o.childNodes.length > 2000) o.firstChild.remove(); o.scrollTop = o.scrollHeight; };
  // Metacat has a few bugs of its own, on which it prints "Ooops" and stops with its buttons disabled.
  const halted = () => {
    const t = document.createElement('button'); t.textContent = 'Carry on'; t.id = 'b-carry';
    $('status').textContent = 'Metacat has hit a bug in the original program and stopped. '; $('status').append(t);
    t.onclick = () => { $('status').textContent = ''; event("eval\x1f\x1f(begin (set! *running?* #f) (tell *control-panel* 'switch-to-input-mode) (tell *control-panel* 'reset-current-problem))"); };
  };
  let M;
  try {
    const [wasm, petite, metacat] = await Promise.all([unpack(ASSETS.wasm), unpack(ASSETS.petite), unpack(ASSETS.metacat)]);
    M = await ChezModule({ wasmBinary: wasm, print: say, printErr: say, hostSend: Tk.receive, hostAsk: Tk.ask });
    M.FS.writeFile('/petite.boot', petite); M.FS.writeFile('/metacat.boot', metacat); M.FS.writeFile('/help.txt', ASSETS.help);
    await Promise.all(['bold', 'italic', 'normal', 'italic bold'].flatMap(s => ['MetaSans', 'MetaSerif'].map(f => document.fonts.load(`${s} 16px ${f}`))));
    M._mc_boot();
  } catch (e) { console.error(e); return fail('Metacat could not start: ' + e.message); }

  // ------------------------------------------------ the clock
  let inside = false, timer = 0; const waiting = [], chan = new MessageChannel();
  const deliver = s => M.ccall('mc_event', null, ['string'], [s]);
  function pump() {
    clearTimeout(timer); timer = 0;
    if (inside) return;
    inside = true; let w;
    try { while (waiting.length) deliver(waiting.shift()); w = M._mc_pump(14); }
    catch (e) { console.error(e); fail('Metacat stopped: ' + e.message); return; }
    inside = false;
    if (waiting.length || w === 0) chan.port2.postMessage(0); else if (w > 0) timer = setTimeout(pump, w);
  }
  chan.port1.onmessage = pump;
  const event = s => { waiting.push(s); if (!inside) { clearTimeout(timer); timer = 0; chan.port2.postMessage(0); } };
  Tk.onEvent = event;
  Tk.onError = m => { say(m); $('status').textContent = 'Scheme error: ' + m; };

  // ------------------------------------------------ arranging the windows
  // The original left this to the window manager and the user.
  const at = {};
  const top = t => Tk.tops().find(w => (w.props.title || '') === t);
  function arrange() {
    const G = 8, D = $('desktop'), put = (t, x, y) => { const w = top(t); if (w) { Tk.moveTop(w, Math.round(x), Math.round(y)); at[t] = w; } };
    const size = t => { const w = top(t); return w ? [w.win.offsetWidth, w.win.offsetHeight] : [0, 0]; };
    const [cw, ch] = size('Metacat Control Panel'), [mw, mh] = size('Commentary'), [ww, wh] = size('Workspace'), [kw, kh] = size('Coderack');
    const [ew] = size('Episodic Memory'), [tw] = size('Temperature'), [sw, sh] = size('Slipnet'), [bw, bh] = size('Top Themes');
    const left = Math.max(cw + G + tw, mw + G + ew);
    put('Metacat Control Panel', 0, 0); put('Temperature', left - tw, 0);
    const y1 = Math.max(ch, size('Temperature')[1]) + G;
    put('Commentary', 0, y1); put('Episodic Memory', mw + G, y1);
    const x2 = left + G; put('Workspace', x2, 0);
    const x3 = x2 + ww + G; put('Coderack', x3, 0); put('Vertical Themes', x3 + kw + G, 0);
    const y2 = wh + G; put('Slipnet', x2, y2);
    const x4 = x2 + sw + G, y3 = Math.max(kh + G, y2); put('Top Themes', x4, y3); put('Bottom Themes', x4, y3 + bh + G);
    put('Temporal Trace', x2, Math.max(y2 + sh, y3 + 2 * (bh + G)) + G);
    put('EEG', 60, 200); put('Logo', 80, 120);
    if (at['Metacat Control Panel']) Tk.raise(at['Metacat Control Panel']);
    D.scrollTo(0, 0);
  }
  Tk.onReady = () => {
    $('loading').style.display = 'none'; arrange();
    $('status').textContent = 'Type a problem such as  abc abd xyz  in the Control Panel and press Go.';
    if (!location.hash.includes('quiet')) $('about').classList.add('open');
    document.body.dataset.ready = '1';
  };

  // ------------------------------------------------ the parts that are not Metacat
  $('b-arr').onclick = arrange;
  $('b-about').onclick = () => $('about').classList.toggle('open');
  $('b-repl').onclick = () => { $('repl').classList.toggle('open'); $('replin').focus(); };
  document.querySelectorAll('[data-close]').forEach(b => b.onclick = () => $(b.dataset.close).classList.remove('open'));
  document.addEventListener('keydown', e => { if (e.key === 'Escape') $('about').classList.remove('open'); });
  const hist = []; let hi = 0;
  $('replform').onsubmit = e => { e.preventDefault(); const v = $('replin').value.trim(); if (!v) return; hist.push(v); hi = hist.length; say('> ' + v); $('replin').value = ''; event('eval\x1f\x1f' + v); };
  $('replin').onkeydown = e => { if (e.key === 'ArrowUp' && hi > 0) $('replin').value = hist[--hi]; if (e.key === 'ArrowDown') $('replin').value = hist[++hi] || (hi = hist.length, ''); };
  $('b-src').onclick = () => {
    const a = document.createElement('a'); a.download = 'metacat-restoration-source.tar.gz';
    a.href = URL.createObjectURL(new Blob([Uint8Array.from(atob(ASSETS.source), c => c.charCodeAt(0))], { type: 'application/gzip' }));
    a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 60000);
  };
  $('lic').querySelector('pre').textContent = ASSETS.licences;
  document.querySelectorAll('[data-try]').forEach(b => b.onclick = () => {
    $('about').classList.remove('open');
    event(`eval\x1f\x1f(tell *control-panel* 'run-new-problem '(${b.dataset.try}))`);
  });
  matchMedia(`(resolution: ${devicePixelRatio}dppx)`).addEventListener('change', Tk.repaint);

  // Metacat's own (setup scale): shrink its windows to suit the screen.
  // (Title bars, scrollbars and the Control Panel keep their size; the rest shrinks.)
  const q = /scale=(\d+)/.exec(location.hash), vw = innerWidth, vh = innerHeight, sw = Math.max(screen.width, vw), sh = Math.max(screen.height, vh);
  const fit = Math.min((vw - 76) / 1860, (vw - (sh > 1024 ? 512 : 436)) / 1262, (vh - 252) / 898);
  const pct = q ? Math.max(20, Math.min(300, +q[1])) : Math.max(55, Math.min(100, Math.floor(100 * fit)));
  event(`start\x1f${sw}\x1f${sh}\x1f${pct}/100`);
  window.MetacatDebug = { event, pump, M, arrange };
})();
