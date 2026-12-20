const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 1280, height: 720 }, recordVideo: { dir: 'vid', size: { width: 1280, height: 720 } } });
  const p = await ctx.newPage();
  await p.goto('file://' + path.resolve(process.argv[2]) + '?tour=1');
  await p.waitForFunction(() => window.tourDone === true, null, { timeout: 300000, polling: 500 });
  await p.waitForTimeout(500);
  const v = p.video(); await ctx.close(); console.log(await v.path()); await b.close();
})();
