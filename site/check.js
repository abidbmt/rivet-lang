// The docs on the built site: every link between pages lands on its page and
// heading, and every sample with "Open in the playground" compiles there
// (a `fails` sample doesn't). Run after build.sh: node site/check.js
const {chromium} = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const root = path.join(__dirname, 'build');
const types = {'.wasm': 'application/wasm', '.html': 'text/html', '.json': 'application/json'};
const server = http.createServer((q, r) => {
  const f = path.join(root, decodeURIComponent(q.url.split('?')[0]).replace(/^\/$/, '/index.html'));
  if (!f.startsWith(root) || !fs.existsSync(f)) { r.writeHead(404); return r.end(); }
  r.writeHead(200, {'content-type': types[path.extname(f)] || 'text/plain'});
  r.end(fs.readFileSync(f));
}).listen(0);
(async () => {
  const browser = await chromium.launch();
  const wrong = [];
  const open = async () => {
    const p = await (await browser.newContext()).newPage();
    p.on('pageerror', e => wrong.push('the page stopped: ' + e));
    await p.goto(`http://localhost:${server.address().port}/#docs`);
    await p.waitForFunction(() => /Compiled|mistake/.test(document.getElementById('status').textContent), null, {timeout: 60000});
    return p;
  };
  const first = await open();
  const pages = [...new Set(await first.$$eval('#docs-nav a', as => as.map(a => a.getAttribute('href'))))];
  let samples = 0;
  const left = [...pages];
  // Four tabs side by side, each taking the next page.
  await Promise.all([first, open(), open(), open()].map(async tab => {
    const p = await tab;
    const go = h => p.evaluate(h => new Promise(done => { location.hash = h; setTimeout(done, 30); }), h);
    for (let page; (page = left.shift());) {
      await go(page);
      for (const link of await p.$$eval('#docs-page a[href^="#docs"]', as => as.map(a => a.getAttribute('href')))) {
        await go(link);
        const h = link.slice(1), cut = h.indexOf('--');
        const [id, part] = cut < 0 ? [h, ''] : [h.slice(0, cut), h.slice(cut + 2)];
        const there = await p.evaluate(([id, part]) => decodeURIComponent(location.hash.slice(1)).split('--')[0] === id && !!document.querySelector('#docs-page h1') && (!part || !!document.getElementById(part)), [id, part]);
        if (!there) wrong.push(`${page}: the link ${link} goes nowhere`);
      }
      await go(page);
      const n = await p.$$eval('#docs-page [data-sample]', bs => bs.length);
      for (let k = 0; k < n; k++) {
        const fails = await p.evaluate(k => document.querySelectorAll('#docs-page [data-sample]')[k].closest('.snip').classList.contains('fails'), k);
        await p.evaluate(k => document.querySelectorAll('#docs-page [data-sample]')[k].click(), k);
        const said = await p.textContent('#status');
        samples++;
        if (fails !== /mistake/.test(said)) wrong.push(`${page}, sample ${k + 1}: ${said}`);
        await go(page);
      }
    }
  }));
  console.log(`${pages.length} pages, ${samples} samples that open in the playground`);
  for (const w of wrong) console.log(w);
  await browser.close();
  server.close();
  process.exit(wrong.length ? 1 : 0);
})();
