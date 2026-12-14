// Convierte un SVG a PNG con el Chromium de Playwright.
// Uso: node tools/evidencia/svg_a_png.js entrada.svg salida.png [escala]
const fs = require("fs");
const path = require("path");
const { chromium } = require("playwright");

(async () => {
  const [entrada, salida, escalaTxt] = process.argv.slice(2);
  if (!entrada || !salida) {
    console.error("Uso: node svg_a_png.js entrada.svg salida.png [escala]");
    process.exit(1);
  }
  const svg = fs.readFileSync(entrada, "utf8");
  const ancho = Number(/width="(\d+)"/.exec(svg)[1]);
  const alto = Number(/height="(\d+)"/.exec(svg)[1]);
  const escala = Number(escalaTxt || 1);
  const navegador = await chromium.launch();
  const pagina = await navegador.newPage({ viewport: { width: ancho, height: alto }, deviceScaleFactor: escala });
  await pagina.setContent(`<html><body style="margin:0">${svg}</body></html>`);
  await pagina.screenshot({ path: path.resolve(salida), fullPage: true });
  await navegador.close();
  console.log(`PNG: ${salida}`);
})();
