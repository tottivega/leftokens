// Packs everything into one self-contained file: dist/metacat.html
import fs from 'fs'; import zlib from 'zlib';
const rd = (f, e) => fs.readFileSync(f, e), gz = f => zlib.gzipSync(rd(f), { level: 9 }).toString('base64');
const pick = f => fs.existsSync('build/chunked/' + f) ? 'build/chunked/' + f : 'build/' + f;
const fonts = [['Sans', 'Regular', 'normal', 'normal'], ['Sans', 'Bold', 'bold', 'normal'], ['Sans', 'Italic', 'normal', 'italic'], ['Sans', 'BoldItalic', 'bold', 'italic'],
  ['Serif', 'Regular', 'normal', 'normal'], ['Serif', 'Bold', 'bold', 'normal'], ['Serif', 'Italic', 'normal', 'italic'], ['Serif', 'BoldItalic', 'bold', 'italic']]
  .map(([f, n, w, s]) => `@font-face{font-family:Meta${f};font-weight:${w};font-style:${s};src:url(data:font/woff2;base64,${rd(`build/fonts/${f}-${n}.woff2`).toString('base64')})}`).join('\n');
const assets = `const ASSETS={wasm:"${gz('build/chez.wasm')}",petite:"${gz(pick('petite.boot'))}",metacat:"${gz(pick('metacat.boot'))}",help:${JSON.stringify(rd('vendor/dl/Metacat/help.txt', 'utf8'))}};`;
const extra = `ASSETS.source="${rd('build/source.tar.gz').toString('base64')}";ASSETS.licences=${JSON.stringify(rd('build/licences.txt', 'utf8'))};`;
const js = [assets, extra, rd('build/chez.js', 'utf8'), rd('src/metrics.js', 'utf8'), rd('src/tk.js', 'utf8'), rd('src/main.js', 'utf8')].join('\n').replace(/<\/script/g, '<\\/script');
const html = rd('src/page.html', 'utf8').replace('/*FONTS*/', () => fonts).replace('/*SCRIPT*/', () => js);
fs.mkdirSync('dist', { recursive: true }); fs.writeFileSync('dist/metacat.html', html);
console.log('dist/metacat.html', (html.length / 1e6).toFixed(2), 'MB');
