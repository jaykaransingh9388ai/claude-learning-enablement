const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 });
  const url = 'file://' + path.resolve(process.argv[2]);
  const out = process.argv[3];
  const shots = [
    ['home', null], ['catalogue', null], ['course', null],
    ['lesson', async () => { await p.click('#complete'); await p.evaluate(() => window.scrollTo(0, 0)); }],
    ['quiz', async () => { for (const s of ['#q1a','#q2a','#q3a']) await p.click(s); await p.click('#submit'); await p.waitForTimeout(800); }],
    ['dashboard', null], ['certificate', null],
    ['verify', async () => { await p.fill('#code', 'CLH-7Q4M-2KXD'); await p.click('#check'); }],
    ['admin', null],
    ['editor', async () => { await p.click('#publish'); await p.waitForTimeout(200); }],
  ];
  for (const [id, fn] of shots) {
    await p.goto(url + '?screen=' + id); await p.waitForTimeout(300);
    if (fn) await fn();
    await p.screenshot({ path: `${out}/screen-${id}.png` });
  }
  await b.close();
})();
