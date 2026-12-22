// tk.js -- the few parts of Tk 8.6 that Metacat needs, for the browser: a retained
// canvas, the packer, classic grey widgets, cascading menus, and a small window manager.
// It obeys records sent by src/swl-shim.ss.
// Part of the 2026 browser restoration of Metacat.  GPL v2 or later.
'use strict';
const Tk = (() => {
  const W = new Map();                    // id -> widget
  const desktop = document.getElementById('desktop');
  const SB = 15, TITLE = 24, GREY = '#d9d9d9';
  let sendEvent = () => {}, zTop = 10, onReady = () => {}, onError = () => {};
  const ev = (...f) => sendEvent(f.join('\x1f'));
  const el = (tag, cls, parent) => { const e = document.createElement(tag); if (cls) e.className = cls; if (parent) parent.append(e); return e; };

  // ---------------------------------------------------------------- fonts
  // A font key is <H|T|C><b|-><i|-><size>; size > 0 is points at 96 dpi, < 0 is pixels.
  const FAMILY = { H: 'MetaSans, "Liberation Sans", Arial, Helvetica, sans-serif', T: 'MetaSerif, "Liberation Serif", "Times New Roman", Times, serif', C: '"Liberation Mono", "Courier New", Courier, monospace' };
  const fontCache = new Map();
  function font(key) {
    let f = fontCache.get(key);
    if (!f) {
      const size = +key.slice(3), px = size > 0 ? size * 96 / 72 : -size;
      const fam = key[0] === 'C' ? 'H' : key[0], st = key.slice(1, 3);
      const near = size > 0 ? Math.max(5, Math.min(40, size)) : Math.min(-4, Math.max(-72, size));
      const m = TK_METRICS[fam + st + size] || TK_METRICS[fam + st + near];
      f = { css: `${st[1] === 'i' ? 'italic ' : ''}${st[0] === 'b' ? 'bold ' : ''}${px}px ${FAMILY[key[0]]}`, line: m[0], ascent: m[1], w: Array.from(m[2], c => c.charCodeAt(0) - 48) };
      fontCache.set(key, f);
    }
    return f;
  }
  const chW = (f, c) => { const i = c.charCodeAt(0) - 32; return f.w[i >= 0 && i < 95 ? i : 0]; };
  const textW = (f, s) => { let n = 0; for (const c of s) n += chW(f, c); return n; };
  const DEFAULT_FONT = 'H--10';

  // ---------------------------------------------------------------- canvas
  const dirty = new Set(); let raf = 0;
  const touch = c => { dirty.add(c); if (!raf) raf = requestAnimationFrame(paintAll); };
  function paintAll() { raf = 0; for (const c of dirty) paint(c); dirty.clear(); }

  const DASH = { '. ': [2, 6], '- ': [6, 6] };       // as Tk's DashConvert gives for width 1
  function dash(s, w) { const d = DASH[s]; return d ? d.map(x => x * Math.max(1, w)) : []; }

  function canvasCmd(c, cmd, a) {
    touch(c);
    switch (cmd) {
      case 'create': {
        const it = { type: a[0], xy: [], tag: '', fill: '', outline: '', width: 1, dash: '', state: '' };
        let i = 1;
        for (; i < a.length && !/^-[a-z]/.test(a[i]); i++) it.xy.push(+a[i]);
        for (; i < a.length; i += 2) it[a[i].slice(1)] = a[i + 1];
        it.width = +it.width; it.tag = it.tags || '';
        if (it.type === 'text') layoutText(it);
        // Metacat erases a shape by drawing it again in the background colour.  With antialiasing
        // that would leave a faint outline, so the shape being erased is removed as well.
        if (it.tag === 'eraser') {
          const k = it.type + it.xy.join() + (it.text || '');
          for (const o of c.items) if (!o.dead && o.type === it.type && o.xy[0] === it.xy[0] && o.xy[1] === it.xy[1] && o.type + o.xy.join() + (o.text || '') === k) { o.dead = true; tagSet(c, o.tag).delete(o); c.deadCount = (c.deadCount || 0) + 1; }
        }
        c.items.push(it); tagSet(c, it.tag).add(it); break;
      }
      case 'delete':
        if (a[0] === 'all') { c.items = []; c.tags.clear(); }
        else { const s = c.tags.get(a[0]); if (s && s.size) { for (const it of s) it.dead = true; c.tags.delete(a[0]); c.deadCount = (c.deadCount || 0) + s.size; if (c.deadCount > 200) sweep(c); } }
        break;
      case 'move': { const dx = +a[1], dy = +a[2]; for (const it of select(c, a[0])) { for (let i = 0; i < it.xy.length; i += 2) { it.xy[i] += dx; it.xy[i + 1] += dy; } if (it.type === 'text') layoutText(it); } break; }
      case 'scale': { const fx = +a[3], fy = +a[4]; for (const it of select(c, a[0])) { for (let i = 0; i < it.xy.length; i += 2) { it.xy[i] *= fx; it.xy[i + 1] *= fy; } if (it.type === 'text') layoutText(it); } break; }
      case 'raise': { const s = c.tags.get(a[0]); if (s && s.size) { c.items = c.items.filter(x => !x.dead && !s.has(x)).concat(c.items.filter(x => !x.dead && s.has(x))); c.deadCount = 0; } break; }
      case 'itemconfigure': {
        const items = [...select(c, a[0])];
        for (let i = 1; i < a.length; i += 2) for (const it of items) {
          if (a[i] === '-tags') { const s = c.tags.get(it.tag); if (s) s.delete(it); it.tag = a[i + 1]; tagSet(c, it.tag).add(it); }
          else it[a[i].slice(1)] = a[i + 1];
        }
      }
    }
  }
  const tagSet = (c, t) => { let s = c.tags.get(t); if (!s) c.tags.set(t, s = new Set()); return s; };
  const select = (c, t) => t === 'all' ? c.items.filter(x => !x.dead) : (c.tags.get(t) || []);
  const sweep = c => { c.items = c.items.filter(x => !x.dead); c.deadCount = 0; };

  // Tk lays text out with whole-pixel advances and hangs it from the anchor point (always 's' here).
  function layoutText(it) {
    const f = font(it.font); it.f = f;
    const w = textW(f, it.text);
    it.x0 = Math.round(it.xy[0]) - (w >> 1);
    it.base = Math.round(it.xy[1]) - f.line + f.ascent;
    it.w = w;
  }

  // Metacat recolours a line by drawing the same line again on top. Tk's hard-edged lines cover each other completely;
  // a browser's smoothed ones let the old colour through and grow heavier. So only the topmost of identical lines is drawn.
  function hiddenByTwin(c) {
    const top = new Map(), out = new Set();
    for (let i = c.items.length - 1; i >= 0; i--) {
      const it = c.items[i];
      if (it.state === 'hidden' || (it.type !== 'line' && it.type !== 'oval' && it.type !== 'arc')) continue;
      const k = it.type + it.xy.join() + '|' + (it.start || '') + '|' + (it.extent || '') + (it.style || ''), over = top.get(k);
      if (!over) top.set(k, it);
      else if (over.width >= it.width && (!over.dash || over.dash === it.dash) && (over.fill || !it.fill || it.type === 'line')) out.add(it);
    }
    return out;
  }

  function paint(c) {
    const cv = c.cv, dpr = window.devicePixelRatio || 1, w = c.vw, h = c.vh;
    if (!w || !h || !cv.isConnected) return;
    const pw = Math.round(w * dpr), ph = Math.round(h * dpr);
    if (cv.width !== pw || cv.height !== ph) { cv.width = pw; cv.height = ph; cv.style.width = w + 'px'; cv.style.height = h + 'px'; }
    const g = cv.getContext('2d');
    g.setTransform(dpr, 0, 0, dpr, 0, 0);
    g.fillStyle = c.props['background-color'] || GREY; g.fillRect(0, 0, w, h);
    const ox = -Math.round(c.sx), oy = -Math.round(c.sy);
    g.translate(ox, oy);
    g.lineJoin = 'round'; g.lineCap = 'butt';
    const x1 = -ox - 60, x2 = -ox + w + 60, y1 = -oy - 60, y2 = -oy + h + 60;
    if (c.deadCount) sweep(c);
    const covered = hiddenByTwin(c);
    for (const it of c.items) {
      if (it.state === 'hidden' || covered.has(it)) continue;
      const p = it.xy, t = it.type;
      if (t === 'text') {
        if (it.x0 > x2 || it.x0 + it.w < x1 || it.base < y1 || it.base > y2) continue;
        g.font = it.f.css; g.fillStyle = it.fill || '#000000';
        let x = it.x0;
        for (const ch of it.text) { if (ch !== ' ') g.fillText(ch, x, it.base); x += chW(it.f, ch); }
        continue;
      }
      const odd = (it.width % 2) ? 0.5 : 0;
      if (t === 'rectangle' || t === 'oval' || t === 'arc') {
        const X1 = Math.min(p[0], p[2]), Y1 = Math.min(p[1], p[3]), X2 = Math.max(p[0], p[2]), Y2 = Math.max(p[1], p[3]);
        if (X1 > x2 || X2 < x1 || Y1 > y2 || Y2 < y1) continue;
        g.beginPath();
        if (t === 'rectangle') g.rect(X1 + odd, Y1 + odd, X2 - X1, Y2 - Y1);
        else {
          const cx = (X1 + X2) / 2 + odd, cy = (Y1 + Y2) / 2 + odd, rx = (X2 - X1) / 2, ry = (Y2 - Y1) / 2;
          if (t === 'oval') g.ellipse(cx, cy, rx, ry, 0, 0, 2 * Math.PI);
          else {
            const s = -(+it.start) * Math.PI / 180, e = -(+it.start + +it.extent) * Math.PI / 180;
            if (it.style === 'pieslice') g.moveTo(cx, cy);
            g.ellipse(cx, cy, rx, ry, 0, s, e, +it.extent >= 0);
            if (it.style === 'pieslice') g.closePath();
          }
        }
        if (it.fill && !(t === 'arc' && it.style === 'arc')) { g.fillStyle = it.fill; g.fill(); }
        if (it.outline) stroke(g, it, it.outline);
      } else {                                     // line, polygon
        g.beginPath(); g.moveTo(p[0] + odd, p[1] + odd);
        for (let i = 2; i < p.length; i += 2) g.lineTo(p[i] + odd, p[i + 1] + odd);
        if (t === 'polygon') { g.closePath(); if (it.fill) { g.fillStyle = it.fill; g.fill(); } if (it.outline) stroke(g, it, it.outline); }
        else stroke(g, it, it.fill || '#000000');
      }
    }
  }
  function stroke(g, it, color) { g.strokeStyle = color; g.lineWidth = Math.max(1, it.width); g.setLineDash(dash(it.dash, it.width)); g.stroke(); if (it.dash) g.setLineDash([]); }

  // ---------------------------------------------------------------- scrolled canvas
  // vw,vh: visible size.  region: scroll region.  Scrollbars appear when needed, at left and bottom.
  const region = c => (c.props['scroll-region'] || '0,0,0,0').split(',').map(Number);
  function clampScroll(c) { const r = region(c); c.sx = Math.max(0, Math.min(c.sx, r[2] - c.vw)); c.sy = Math.max(0, Math.min(c.sy, r[3] - c.vh)); }
  function needBars(c) { const r = region(c), s = c.parent && c.parent.cls === 'scrollframe'; return { h: s && r[2] > c.vw, v: s && r[3] > c.vh }; }
  function refreshBars(c) {
    clampScroll(c); const n = needBars(c), r = region(c), sf = c.parent;
    if (!sf || sf.cls !== 'scrollframe') return;
    for (const o of ['v', 'h']) {
      if (n[o] && !sf[o + 'bar']) sf[o + 'bar'] = makeBar(c, o);
      const b = sf[o + 'bar'];
      if (!b) continue;
      b.style.display = n[o] ? '' : 'none';
      const vert = o === 'v', len = vert ? c.vh : c.vw, total = vert ? r[3] : r[2], pos = vert ? c.sy : c.sx;
      const track = len + 2 - 2 * SB, th = Math.max(16, track * len / total), at = SB + (track - th) * (pos / Math.max(1, total - len));
      b.thumb.style[vert ? 'top' : 'left'] = at + 'px'; b.thumb.style[vert ? 'height' : 'width'] = th + 'px';
      b.info = { track, th, max: total - len };
    }
    touch(c);
  }
  function makeBar(c, o) {
    const v = o === 'v', b = el('div', 'tk-bar tk-bar-' + o, c.parent.el);
    const a1 = el('div', 'tk-arrow a1', b), a2 = el('div', 'tk-arrow a2', b);
    a1.textContent = v ? '▲' : '◀'; a2.textContent = v ? '▼' : '▶';
    b.thumb = el('div', 'tk-thumb', b);
    const by = d => { c[v ? 'sy' : 'sx'] += d; refreshBars(c); };
    a1.onpointerdown = () => by(-30); a2.onpointerdown = () => by(30);
    b.onpointerdown = e => { if (e.target === b) { const r = b.thumb.getBoundingClientRect(); by((v ? e.clientY < r.top : e.clientX < r.left) ? -(v ? c.vh : c.vw) : (v ? c.vh : c.vw)); } };
    b.thumb.onpointerdown = e => { const p0 = v ? e.clientY : e.clientX, s0 = c[v ? 'sy' : 'sx']; drag(e, m => { c[v ? 'sy' : 'sx'] = s0 + ((v ? m.clientY : m.clientX) - p0) * b.info.max / Math.max(1, b.info.track - b.info.th); refreshBars(c); }); };
    return b;
  }
  function drag(e, move, up) {
    e.preventDefault(); e.stopPropagation();
    const m = x => move(x), u = () => { window.removeEventListener('pointermove', m); window.removeEventListener('pointerup', u); window.removeEventListener('pointercancel', u); if (up) up(); };
    window.addEventListener('pointermove', m); window.addEventListener('pointerup', u); window.addEventListener('pointercancel', u);
  }
  function initCanvas(c) {
    c.items = []; c.tags = new Map(); c.sx = c.sy = 0; c.cv = el('canvas', '', c.el);
    c.cv.addEventListener('pointerdown', e => {
      const r = c.cv.getBoundingClientRect(), mods = [];
      if (e.shiftKey) mods.push('shift'); if (e.ctrlKey) mods.push('control');
      mods.push(e.button === 2 ? 'right-button' : 'left-button');
      ev('mouse', c.id, Math.round(e.clientX - r.left) + 1, Math.round(e.clientY - r.top) + 1, mods.join(','));
    });
    c.cv.addEventListener('contextmenu', e => e.preventDefault());
    c.cv.addEventListener('wheel', e => { const n = needBars(c); if (!n.h && !n.v) return; e.preventDefault(); if (n.v) c.sy += e.deltaY; if (n.h) c.sx += n.v ? e.deltaX : (e.deltaX || e.deltaY); refreshBars(c); }, { passive: false });
  }

  // ---------------------------------------------------------------- packer (Tk's algorithm)
  const num = (w, p, d) => w.props[p] === undefined ? d : +w.props[p];
  function request(w) {                               // natural size
    const f = font(w.props.font || DEFAULT_FONT);
    switch (w.cls) {
      case 'canvas': return [c_w(w) + 2, c_h(w) + 2];
      case 'label': { const l = (w.props.title || '').split('\n'); return [Math.max(...l.map(s => textW(f, s))) + 4, l.length * f.line + 4]; }
      case 'button': { const t = num(w, 'traversal-thickness', 1); return [textW(f, w.props.title || '') + 24 + 2 * t, f.line + 10 + 2 * t]; }
      case 'entry': return [num(w, 'width/char', 20) * chW(f, '0') + 6, f.line + 6];
      case 'scale': return [num(w, 'length', 100) + 6, num(w, 'width', 15) + 8];
      case 'text': return [660, 420];
      case 'scrollframe': { const c = w.kids.find(k => k.cls === 'canvas' || k.cls === 'text'); if (!c) return [0, 0]; const r = request(c); if (c.cls === 'canvas') { const n = needBars(c); if (n.v) r[0] += SB; if (n.h) r[1] += SB; } return r; }
    }
    if (!w.packed.length) return [num(w, 'width', 0), num(w, 'height', 0)];
    let W0 = 0, H0 = 0, mw = 0, mh = 0;
    for (const s of w.packed) {
      const [rw, rh] = request(s);
      if (s.pack.side === 'top' || s.pack.side === 'bottom') { mw = Math.max(mw, rw + W0); H0 += rh; } else { mh = Math.max(mh, rh + H0); W0 += rw; }
    }
    return [Math.max(mw, W0), Math.max(mh, H0)];
  }
  const c_w = c => c.vw || num(c, 'width', 100), c_h = c => c.vh || num(c, 'height', 100);
  function place(w, x, y, wd, ht) {
    if (w.cls === 'button') { const t = num(w, 'traversal-thickness', 1); x += t; y += t; wd -= 2 * t; ht -= 2 * t; }
    Object.assign(w.el.style, { left: x + 'px', top: y + 'px', width: Math.max(0, wd) + 'px', height: Math.max(0, ht) + 'px' });
    w.box = [wd, ht];
    if (w.cls === 'canvas') { if (!w.vw) { w.vw = num(w, 'width', 100); w.vh = num(w, 'height', 100); } touch(w); return; }
    if (w.cls === 'scrollframe') {
      const c = w.kids.find(k => k.cls === 'canvas' || k.cls === 'text'); if (!c) return;
      const n = c.cls === 'canvas' ? needBars(c) : {};
      place(c, n.v ? SB : 0, 0, wd - (n.v ? SB : 0), ht - (n.h ? SB : 0)); if (c.cls === 'canvas') refreshBars(c); return;
    }
    let cx = 0, cy = 0, cw = wd, ch = ht;
    w.packed.forEach((s, i) => {
      const [rw, rh] = request(s), p = s.pack; let fx, fy, fw, fh;
      if (p.side === 'top' || p.side === 'bottom') {
        fw = cw; fh = p.expand && i === w.packed.length - 1 ? ch : rh; fx = cx; fy = p.side === 'top' ? cy : cy + ch - fh; ch -= fh; if (p.side === 'top') cy += fh;
      } else {
        fh = ch; fw = p.expand && i === w.packed.length - 1 ? cw : rw; fy = cy; fx = p.side === 'left' ? cx : cx + cw - fw; cw -= fw; if (p.side === 'left') cx += fw;
      }
      const sw = p.fill === 'both' || p.fill === 'x' ? fw : Math.min(rw, fw), sh = p.fill === 'both' || p.fill === 'y' ? fh : Math.min(rh, fh);
      place(s, fx + (p.anchor.includes('w') ? 0 : Math.round((fw - sw) / 2)), fy + (p.anchor === 'n' ? 0 : Math.round((fh - sh) / 2)), sw, sh);
    });
  }
  const layoutQueue = new Set();
  const relayout = w => { while (w && w.cls !== 'toplevel') w = w.parent; if (w) layoutQueue.add(w); };
  function layoutTop(t) {
    let [w, h] = request(t);
    const mb = t.menubar ? 28 : 0;
    if (t.menubar) { w = Math.max(w, t.menubar.scrollWidth); }
    t.body.style.width = w + 'px'; t.body.style.height = h + 'px';
    t.win.style.width = w + 'px'; t.win.style.height = (h + mb + TITLE) + 'px';
    t.w = w; t.h = h; let x = 0, y = 0;
    // a toplevel packs its children itself
    const save = t.el; t.el = t.body; place(t, 0, 0, w, h); t.el = save;
  }

  // ---------------------------------------------------------------- toplevels
  function makeTop(t) {
    t.win = el('div', 'tk-win', desktop); t.el = t.win; t.x = 40 + 24 * (W.size % 12); t.y = 40 + 20 * (W.size % 12);
    const bar = el('div', 'tk-title', t.win); t.caption = el('span', '', bar);
    const x = el('button', 'tk-close', bar); x.textContent = '×'; x.title = 'Close'; x.onclick = e => { e.stopPropagation(); if (t.ctl) return; ev('close', t.id); };
    x.onpointerdown = e => e.stopPropagation();
    t.body = el('div', 'tk-body', t.win);
    t.win.addEventListener('pointerdown', () => raise(t), true);
    bar.onpointerdown = e => { const x0 = e.clientX - t.x, y0 = e.clientY - t.y; drag(e, m => moveTop(t, Math.max(-200, m.clientX - x0), Math.max(0, m.clientY - y0))); };
    moveTop(t, t.x, t.y); raise(t);
  }
  function moveTop(t, x, y) { t.x = x; t.y = y; t.win.style.left = x + 'px'; t.win.style.top = y + 'px'; }
  function raise(t) { t.win.style.zIndex = ++zTop; }
  function lower(t) { t.win.style.zIndex = 1; }
  function makeResizable(t) {
    if (t.grip) return; t.grip = el('div', 'tk-grip', t.win);
    t.grip.onpointerdown = e => {
      const c = findCanvas(t); if (!c) return; const w0 = c.vw, h0 = c.vh, x0 = e.clientX, y0 = e.clientY;
      drag(e, m => {
        let w = Math.max(60, Math.round(w0 + m.clientX - x0)), h = Math.max(30, Math.round(h0 + m.clientY - y0));
        if (t.aspect) { if (w / h > t.aspect) w = Math.round(h * t.aspect); else h = Math.round(w / t.aspect); }
        setCanvasSize(c, w, h);
      });
    };
  }
  const findCanvas = w => { for (const k of w.kids) { if (k.cls === 'canvas') return k; const c = findCanvas(k); if (c) return c; } return null; };
  function setCanvasSize(c, w, h) { if (c.vw === w && c.vh === h) return; c.vw = w; c.vh = h; relayout(c); flushLayout(); ev('configure', c.id, w, h); }

  // ---------------------------------------------------------------- menus
  const menuItems = m => m.items.map(id => W.get(id)).filter(Boolean);
  let openMenus = [];
  function closeMenus(depth = 0) { while (openMenus.length > depth) openMenus.pop().remove(); if (!depth) document.querySelectorAll('.tk-mb-on').forEach(e => e.classList.remove('tk-mb-on')); }
  document.addEventListener('pointerdown', e => { if (!e.target.closest('.tk-menu,.tk-menubar')) closeMenus(); });
  function openMenu(menu, x, y, depth) {
    closeMenus(depth);
    const box = el('div', 'tk-menu', document.body); openMenus.push(box); box.setAttribute('role', 'menu');
    for (const it of menuItems(menu)) {
      if (it.cls === 'separator-menu-item') { el('div', 'tk-sep', box); continue; }
      const r = el('button', 'tk-mi', box), on = it.props.enabled !== ''; r.setAttribute('role', 'menuitem');
      r.style.font = font(it.props.font || DEFAULT_FONT).css; r.style.color = it.props['foreground-color'] || '#000';
      if (it.props['background-color']) r.style.background = it.props['background-color'];
      if (it.cls === 'check-menu-item') { const c = el('span', 'tk-check', r); if (it.props.selected) c.classList.add('on'); }
      el('span', '', r).textContent = it.props.title || ''; if (!on) r.classList.add('off');
      const sub = it.cls === 'cascade-menu-item' && W.get(+it.props.menu);
      if (sub) el('span', 'tk-sub', r).textContent = '▶';
      const pop = () => { if (sub && on) { const b = r.getBoundingClientRect(); openMenu(sub, b.right, b.top, depth + 1); } else closeMenus(depth + 1); };
      r.onpointerenter = pop;
      r.onclick = () => { if (!on) return; if (sub) return pop(); closeMenus(); ev('action', it.id); };
    }
    const b = box.getBoundingClientRect();
    box.style.left = Math.max(0, Math.min(x, innerWidth - b.width - 4)) + 'px'; box.style.top = Math.max(0, Math.min(y, innerHeight - b.height - 4)) + 'px';
  }
  function renderMenubar(t) {
    if (!t.menubar) { t.menubar = el('div', 'tk-menubar'); t.win.insertBefore(t.menubar, t.body); t.menubar.setAttribute('role', 'menubar'); }
    t.menubar.replaceChildren();
    for (const it of menuItems(t.menu)) {
      const b = el('button', 'tk-mb', t.menubar), on = it.props.enabled !== '';
      b.textContent = it.props.title || ''; b.style.font = font(it.props.font || DEFAULT_FONT).css; if (!on) b.classList.add('off');
      it.bar = t;
      const sub = W.get(+it.props.menu), open = () => { const r = b.getBoundingClientRect(); closeMenus(); b.classList.add('tk-mb-on'); openMenu(sub, r.left, r.bottom, 0); };
      b.onclick = () => { if (!on || !it.props.title.trim()) return; if (sub) { b.classList.contains('tk-mb-on') ? closeMenus() : open(); } else { closeMenus(); ev('action', it.id); } };
      b.onpointerenter = () => { if (on && sub && openMenus.length) open(); };
    }
    layoutQueue.add(t);
  }

  // ---------------------------------------------------------------- widgets
  function make(id, cls, parent) {
    const w = { id, cls, parent: W.get(parent) || null, kids: [], packed: [], props: {} };
    W.set(id, w); if (w.parent) w.parent.kids.push(w);
    if (cls === 'menu' || cls.endsWith('menu-item')) return;
    if (cls === 'toplevel') return makeTop(w);
    const host = w.parent && (w.parent.body || w.parent.el);
    if (cls === 'entry') {
      const i = w.el = el('input', 'tk-entry', host); i.type = 'text'; i.spellcheck = false; i.autocomplete = 'off'; i.autocapitalize = 'none';
      i.onkeydown = e => { if (e.key === 'Enter') ev('action', id); };
    } else if (cls === 'button') { w.el = el('button', 'tk-button', host); w.el.onclick = () => ev('action', id); }
    else if (cls === 'scale') {
      w.el = el('input', 'tk-scale', host); w.el.type = 'range'; w.el.min = 0; w.el.max = 100; w.el.setAttribute('aria-label', 'Speed');
      w.el.oninput = () => ev('action', id, w.el.value);
    } else if (cls === 'text') w.el = el('pre', 'tk-text', host);
    else w.el = el('div', 'tk-' + cls, host);
    w.el.style.position = 'absolute'; w.el.style.display = 'none';
    if (cls === 'canvas') initCanvas(w);
  }
  function setProp(w, name, vals) {
    const v = vals.join(','); w.props[name] = v; const s = w.el && w.el.style;
    if (w.cls.endsWith('menu-item')) { if (w.bar) renderMenubar(w.bar); return; }
    if (w.cls === 'toplevel') {
      if (name === 'title') { w.caption.textContent = v; w.ctl = v === 'Metacat Control Panel'; w.win.dataset.title = v; }
      else if (name === 'geometry') geometry(w, v);
      else if (name === 'background-color') w.body.style.background = v;
      else if (name === 'resizable' && vals[0] === '1') makeResizable(w);
      else if (name === 'aspect-ratio-bounds') w.aspect = +vals[0];
      else if (name === 'menu') { w.menu = W.get(+v); renderMenubar(w); }
      return;
    }
    switch (name) {
      case 'title': w.el.textContent = v; relayout(w); break;
      case 'foreground-color': s.color = v; break;
      case 'background-color': s.backgroundColor = v; if (w.cls === 'canvas') touch(w); break;
      case 'active-background-color': s.setProperty('--active', v); break;
      case 'traversal-thickness': s.setProperty('--trav', v + 'px'); break;
      case 'traversal-background-color': s.setProperty('--travbg', v); break;
      case 'font': s.font = font(v).css; relayout(w); break;
      case 'enabled': w.el.disabled = v === ''; break;
      case 'justify': s.textAlign = v; break;
      case 'value': if (w.cls === 'scale') w.el.value = v; break;
      case 'scroll-region': if (w.vw) { const b = needBars(w), had = w.bars || ''; w.bars = '' + b.h + b.v; if (had !== w.bars) relayout(w); refreshBars(w); } break;
      case 'width': case 'height': if (w.cls === 'canvas') { w[name === 'width' ? 'vw' : 'vh'] = +v; } relayout(w); break;
    }
  }
  function geometry(t, g) { const p = /^(?:(\d+)x(\d+))?(?:\+(-?\d+)\+(-?\d+))?$/.exec(g); if (p && p[3] !== undefined) moveTop(t, +p[3], +p[4]); }
  function destroy(w) {
    for (const k of w.kids) destroy(k); W.delete(w.id); if (w.el) w.el.remove();
    if (w.parent) { w.parent.kids = w.parent.kids.filter(k => k !== w); w.parent.packed = w.parent.packed.filter(k => k !== w); }
  }
  function flushLayout() { for (const t of layoutQueue) if (W.has(t.id)) layoutTop(t); layoutQueue.clear(); }

  function receive(str) {
    for (const rec of str.split('\x1e')) {
      if (!rec) continue;
      const a = rec.split('\x1f'), op = a[0], w = W.get(+a[1]);
      if (op === 'c') { if (w) canvasCmd(w, a[2], a.slice(3)); continue; }
      switch (op) {
        case 'new': make(+a[1], a[2], +a[3]); break;
        case 'items': w.items = a[2].split(',').map(Number); break;
        case 'prop': if (w) setProp(w, a[2], a.slice(3)); break;
        case 'pack': { const p = w.parent; p.packed = p.packed.filter(k => k !== w); p.packed.push(w); w.pack = { side: a[2], fill: a[3], expand: a[4] === '1', anchor: a[5] }; w.el.style.display = ''; relayout(w); break; }
        case 'unpack': if (w.parent) w.parent.packed = w.parent.packed.filter(k => k !== w); w.el.style.display = 'none'; relayout(w); break;
        case 'show': w.win.style.display = ''; raise(w); if (Tk.onShow) Tk.onShow(w); break;
        case 'hide': w.win.style.display = 'none'; break;
        case 'raise': { let t = w; while (t && t.cls !== 'toplevel') t = t.parent; if (t) raise(t); break; }
        case 'lower': if (w.win) lower(w); break;
        case 'geometry': geometry(w, a[2]); break;
        case 'destroy': if (w) destroy(w); break;
        case 'set-focus': if (w && w.el) { flushLayout(); const f = w.cls === 'toplevel' ? w.win.querySelector('input,button.tk-button') : w.el; if (f && matchMedia('(pointer: fine)').matches) f.focus({ preventScroll: true }); } break;
        case 'insert': if (w.cls === 'entry') w.el.value += a[2]; else w.el.textContent += a[2]; break;
        case 'delete-all': w.el.value = ''; break;
        case 'select-range': w.el.setSelectionRange(+a[2], +a[3]); break;
        case 'vscroll': flushLayout(); w.sy = +a[2] * region(w)[3]; refreshBars(w); break;
        case 'download': { const l = el('a'); l.download = a[1]; l.href = URL.createObjectURL(new Blob([a[2]], { type: 'text/plain' })); l.click(); break; }
        case 'ready': flushLayout(); onReady(); break;
        case 'error': onError(a[1]); break;
      }
    }
    flushLayout();
  }
  function ask(str) {
    const a = str.split('\x1f'), w = W.get(+a[1]);
    flushLayout();
    switch (a[0]) {
      case 'geometry': return `${Math.round(w.w || 0)}x${Math.round(w.h || 0)}+${Math.round(w.x)}+${Math.round(w.y)}`;
      case 'width': return w.cls === 'toplevel' ? w.w : (w.box ? w.box[0] - (w.cls === 'canvas' ? 2 : 0) : 0);
      case 'height': return w.cls === 'toplevel' ? w.h : (w.box ? w.box[1] : 0);
      case 'string': return w.el.value;
      case 'canvasx': return (+a[2] - 1 + Math.round(w.sx)) + '.0';
      case 'canvasy': return (+a[2] - 1 + Math.round(w.sy)) + '.0';
    }
    return '';
  }
  const tops = () => [...W.values()].filter(w => w.cls === 'toplevel');
  return {
    receive, ask, tops, moveTop, raise, findCanvas, setCanvasSize, widgets: W, paintAll, TITLE,
    set onEvent(f) { sendEvent = f; }, set onReady(f) { onReady = f; }, set onError(f) { onError = f; }, event: ev, onShow: null,
    repaint() { for (const w of W.values()) if (w.cls === 'canvas') touch(w); },
  };
})();
