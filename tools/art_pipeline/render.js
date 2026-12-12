// Renders SVG layer groups to transparent PNGs with the preinstalled Chromium (Playwright).
// Usage: node render.js <file.svg> <outDir> <scale> [partId ...]
// With no part ids it renders the whole file to <outDir>/composite.png.
// Each part id renders alone (every other part_* group hidden) to <outDir>/<id>.png at full canvas size;
// build_parts.py crops them and records offsets.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

(async () => {
  const [svgPath, outDir, scaleArg, ...parts] = process.argv.slice(2);
  const scale = parseFloat(scaleArg || '1');
  const svg = fs.readFileSync(svgPath, 'utf8');
  const m = svg.match(/width="(\d+)" height="(\d+)"/);
  const w = parseInt(m[1], 10), h = parseInt(m[2], 10);
  fs.mkdirSync(outDir, { recursive: true });
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: w, height: h }, deviceScaleFactor: scale });
  await page.setContent(`<html><body style="margin:0;background:transparent">${svg}</body></html>`);
  const shoot = async (file) => {
    await page.screenshot({ path: path.join(outDir, file), omitBackground: true, clip: { x: 0, y: 0, width: w, height: h } });
  };
  if (parts.length === 0) {
    await shoot('composite.png');
  } else {
    for (const id of parts) {
      await page.evaluate((keep) => {
        document.querySelectorAll('g[id^="part_"]').forEach((g) => {
          g.style.display = g.id === 'part_' + keep ? '' : 'none';
        });
      }, id);
      await shoot(id + '.png');
    }
  }
  await browser.close();
})();
