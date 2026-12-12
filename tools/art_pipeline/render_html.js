// Renders an HTML file to PNG with the preinstalled Chromium. Usage: node render_html.js <in.html> <out.png> <w> <h>
const { chromium } = require('playwright');
(async () => {
  const [inp, out, w, h] = process.argv.slice(2);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: +w, height: +h }, deviceScaleFactor: 1 });
  await page.goto('file://' + require('path').resolve(inp));
  await page.waitForTimeout(300);
  await page.screenshot({ path: out });
  await browser.close();
})();
