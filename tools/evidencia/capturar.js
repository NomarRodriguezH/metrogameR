// Captura de evidencia N4: fotografía una escena exportada desde cámaras con nombre.
// Uso: node tools/evidencia/capturar.js <escena.json> <camaras.json> <directorio_salida>
const fs = require("fs");
const http = require("http");
const path = require("path");
const { chromium } = require("playwright");

const RAIZ = path.resolve(__dirname, "..", "..");
const TIPOS = { ".html": "text/html", ".js": "text/javascript", ".json": "application/json" };

function servidor() {
  // Sirve el repositorio en 127.0.0.1 para que los módulos ES de three.js carguen sin CORS.
  return new Promise((resolve) => {
    const srv = http.createServer((req, res) => {
      const url = decodeURIComponent(req.url.split("?")[0]);
      let archivo = path.join(RAIZ, url);
      if (url.startsWith("/node_modules/")) archivo = path.join(__dirname, url);
      if (url === "/visor.html") archivo = path.join(__dirname, "visor", "visor.html");
      if (!archivo.startsWith(RAIZ) || !fs.existsSync(archivo)) {
        res.writeHead(404);
        return res.end();
      }
      res.writeHead(200, { "Content-Type": TIPOS[path.extname(archivo)] || "application/octet-stream" });
      fs.createReadStream(archivo).pipe(res);
    });
    srv.listen(0, "127.0.0.1", () => resolve(srv));
  });
}

(async () => {
  const [escena, camarasArchivo, salida] = process.argv.slice(2);
  if (!escena || !camarasArchivo || !salida) {
    console.error("Uso: node capturar.js <escena.json> <camaras.json> <salida>");
    process.exit(1);
  }
  const camaras = JSON.parse(fs.readFileSync(camarasArchivo, "utf8"));
  fs.mkdirSync(salida, { recursive: true });
  const srv = await servidor();
  const puerto = srv.address().port;
  const rutaEscena = "/" + path.relative(RAIZ, path.resolve(escena)).split(path.sep).join("/");
  const navegador = await chromium.launch({ args: ["--use-gl=swiftshader", "--enable-unsafe-swiftshader"] });
  const pagina = await navegador.newPage({ viewport: { width: 1280, height: 720 } });
  pagina.on("pageerror", (e) => console.error("Error en visor:", e.message));
  for (const cam of camaras) {
    const url = `http://127.0.0.1:${puerto}/visor.html?escena=${encodeURIComponent(rutaEscena)}&camara=${encodeURIComponent(JSON.stringify(cam))}`;
    await pagina.goto(url);
    await pagina.waitForFunction(() => document.title === "listo", null, { timeout: 60000 });
    const archivo = path.join(salida, `${cam.nombre}.png`);
    await pagina.screenshot({ path: archivo });
    console.log(`PNG: ${archivo}`);
  }
  await navegador.close();
  srv.close();
})();
