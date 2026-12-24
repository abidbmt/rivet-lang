// The docs on the built site: every link between pages lands on its page and
// heading, and every sample with "Open in the playground" compiles there
// (a `fails` sample doesn't). Each small game opens whole and compiles, each large one has its
// page, and a search finds the form that replaces a Luau name. Run after `site/page.py build`:
// node site/check.js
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
  const compiled = p => p.waitForFunction(() => /Compiled|mistake/.test(document.getElementById('status').textContent), null, {timeout: 60000});
  const open = async () => {
    const p = await (await browser.newContext()).newPage();
    p.on('pageerror', e => wrong.push('the page stopped: ' + e));
    await p.goto(`http://localhost:${server.address().port}/#docs`);
    await compiled(p);
    return p;
  };
  const first = await open();
  const pages = [...new Set(await first.$$eval('#docs-nav a', as => as.map(a => a.getAttribute('href'))))];
  let samples = 0;
  const left = [...pages];
  // Four tabs side by side, each taking the next page.
  await Promise.all([first, open(), open(), open()].map(async tab => {
    const p = await tab;
    const go = async h => {
      await p.evaluate(h => { location.hash = h; }, h);
      const id = h.slice(1).split('--')[0];
      await p.waitForFunction(id => document.getElementById('docs-page').dataset.page === id, id, {timeout: 5000}).catch(() => wrong.push(`${h} never showed`));
    };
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
  const games = await first.$$eval('#small-list a', as => as.map(a => a.dataset.game));
  for (const g of games) {
    await first.evaluate(g => { document.getElementById('status').textContent = ''; document.querySelector(`#small-list [data-game="${g}"]`).click(); }, g);
    await compiled(first).catch(() => wrong.push(`${g} never compiled`));
    const said = await first.textContent('#status');
    if (!/Compiled/.test(said)) wrong.push(`${g}: ${said}`);
  }
  for (const g of await first.$$eval('#game-list a', as => as.map(a => a.dataset.game))) {
    await first.evaluate(g => { location.hash = g; }, g);
    await first.waitForSelector(`#game-page [id="${g}-beside"]`, {timeout: 5000}).catch(() => wrong.push(`${g} has no page`));
  }
  await first.evaluate(() => { location.hash = 'docs'; });
  for (const [q, id] of [['RemoteEvent', 'remotes'], ['DataStore', 'saving'], ['task.wait', 'events'], ['leaderboard', 'players']]) {
    await first.fill('#docs-search', q);
    const found = await first.waitForFunction(id => [...document.querySelectorAll('#docs-found a')].slice(0, 5).some(a => a.getAttribute('href').includes(id)), id, {timeout: 5000}).catch(() => null);
    if (!found) wrong.push(`searching ${q} doesn't find ${id} among its first five: ` + (await first.$$eval('#docs-found a', as => as.slice(0, 5).map(a => a.getAttribute('href')))).join(' '));
  }
  console.log(`${games.length} small games, and ${pages.length} pages, ${samples} samples that open in the playground`);
  for (const w of wrong) console.log(w);
  await browser.close();
  server.close();
  process.exit(wrong.length ? 1 : 0);
})();
