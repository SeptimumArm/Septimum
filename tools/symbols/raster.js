// Rasterizes the badge SVGs written by make_svgs.py: smooth 128 px previews and pixel-snapped small sizes.
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const dir = path.join(__dirname, 'svg');
const out = path.join(__dirname, 'png');
fs.mkdirSync(out, { recursive: true });
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  await page.setContent('<html><body></body></html>');
  for (const f of fs.readdirSync(dir).filter(f => f.endsWith('.svg'))) {
    const src = 'data:image/svg+xml;base64,' + fs.readFileSync(path.join(dir, f)).toString('base64');
    for (const n of [20, 24, 32, 128]) {
      const data = await page.evaluate(async ([src, n]) => {
        const img = new Image(); img.src = src; await img.decode();
        const cv = document.createElement('canvas'); cv.width = cv.height = n;
        const ctx = cv.getContext('2d'); ctx.drawImage(img, 0, 0, n, n);
        if (n < 64) { const id = ctx.getImageData(0, 0, n, n), d = id.data; for (let i = 3; i < d.length; i += 4) d[i] = d[i] > 105 ? 255 : 0; ctx.putImageData(id, 0, 0); }
        return cv.toDataURL();
      }, [src, n]);
      fs.writeFileSync(path.join(out, f.replace('.svg', `_${n}.png`)), Buffer.from(data.split(',')[1], 'base64'));
    }
  }
  await browser.close();
  console.log('done');
})();
