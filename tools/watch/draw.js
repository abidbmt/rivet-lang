// What `seen.luau` wrote down, drawn: node tools/watch/draw.js <what to draw>.json, as tools/watch.py writes it.
// Four browsers draw a quarter of the film each. A page keeps the state of the world as the record tells it, and draws
// it with WebGL: boxes, balls, cylinders, wedges and the shapes of the game's .glb files, under one sun with shadows,
// and over it the screen, which the stand-in has laid out as Roblox does. With `stills`, only those looks, and no film.
const {chromium} = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const {spawn} = require('child_process');
const ask = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const files = {'/page.js': path.join(__dirname, 'page.js'), '/record': ask.record};
const models = {};
Object.entries(ask.models).forEach(([name, file], i) => { files['/model' + i] = file; models[name] = '/model' + i; });
const server = http.createServer((q, r) => {
  if (q.url === '/') return r.end('<!DOCTYPE html><meta charset="utf-8"><body style="margin:0"><script src="page.js"></script>');
  if (!files[q.url]) { r.writeHead(404); return r.end(); }
  fs.createReadStream(files[q.url]).pipe(r);
});

(async () => {
  await new Promise(done => server.listen(0, '127.0.0.1', done));
  const times = [];
  for (const line of fs.readFileSync(ask.record, 'latin1').split('\n')) if (line.startsWith('T\t')) times.push(+line.split('\t')[1]);
  const pages = ask.stills ? 2 : 4, shots = ask.record + '.shots';
  fs.rmSync(shots, {recursive: true, force: true});
  fs.mkdirSync(shots);
  const seen = [];
  await Promise.all(Array.from({length: pages}, async (_, k) => {
    const browser = await chromium.launch({args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader']});
    const page = await browser.newPage({viewport: {width: 1280, height: 720}});
    page.on('pageerror', e => { console.error('the drawing stopped: ' + e); process.exit(1); });
    page.on('console', m => { if (!m.text().includes('GL Driver')) console.log(m.text()); });
    await page.exposeFunction('shot', (i, data) => fs.promises.writeFile(path.join(shots, String(i).padStart(6, '0') + '.jpg'), data.slice(23), 'base64'));
    await page.goto(`http://127.0.0.1:${server.address().port}/`);
    const only = ask.stills && ask.stills.filter((_, i) => i % pages === k);
    if (only && !only.length) return browser.close();
    const from = Math.floor(times.length * k / pages), to = Math.floor(times.length * (k + 1) / pages);
    seen.push(...await page.evaluate(([m, b]) => film(m, ...b), [models, only ? [Math.min(...only), Math.max(...only) + 1, only, ask.zero] : [from, to, undefined, ask.zero]]));
    await browser.close();
  }));
  server.close();
  seen.sort((a, b) => a.i - b.i);
  fs.writeFileSync(ask.record + '.light', JSON.stringify(seen));
  if (ask.stills) return;
  const rate = times.length > 1 ? (times.length - 1) / (times.at(-1) - times[0]) : 10;
  await new Promise((done, fail) => spawn('ffmpeg', ['-v', 'error', '-y', '-framerate', rate.toFixed(3), '-i', path.join(shots, '%06d.jpg'),
    '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '24', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', ask.out + '.mp4'], {stdio: 'inherit'})
    .on('exit', code => code ? fail(new Error('ffmpeg ' + code)) : done()));
})();
