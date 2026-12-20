// Records the guided tour with each segment held for its narration clip; writes segment start times.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
(async () => {
  const durs = JSON.parse(fs.readFileSync(process.argv[3]));
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 1280, height: 720 }, recordVideo: { dir: 'vidn', size: { width: 1280, height: 720 } } });
  await ctx.addInitScript(d => { window.NARR = d; }, durs);
  const t0 = Date.now();
  const p = await ctx.newPage();
  await p.goto('file://' + path.resolve(process.argv[2]) + '?tour=1');
  await p.waitForFunction(() => window.tourDone === true, null, { timeout: 600000, polling: 500 });
  await p.waitForTimeout(800);
  const r = await p.evaluate(() => ({ origin: performance.timeOrigin, marks: window.marks }));
  const v = p.video(); await ctx.close();
  const starts = r.marks.map(m => (r.origin + m - t0) / 1000);
  fs.writeFileSync('timing.json', JSON.stringify({ video: await v.path(), starts }));
  console.log(await v.path(), starts.map(x => x.toFixed(2)).join(' '));
  await b.close();
})();
