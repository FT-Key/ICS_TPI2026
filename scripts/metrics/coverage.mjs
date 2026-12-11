// Calcula la cobertura COMPUESTA (lineas + condiciones) al estilo SonarCloud,
// a partir de los reportes Cobertura de coverlet.
//
// Coverage = (lineas cubiertas + condiciones cubiertas) / (total lineas + total condiciones)
//
// Los reportes se unen por (archivo, linea): una linea cuenta como cubierta si
// cualquier suite la ejecuto; de las condiciones se toma el maximo cubierto por
// linea entre reportes (union aproximada, Cobertura solo da el agregado por linea).
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const root = process.cwd();
const dir = join(root, "docs", "metrics", "coverage");
const files = readdirSync(dir).filter((f) => f.endsWith(".xml"));

const merged = new Map(); // key -> { hits, a, b }
let parsed = 0;

for (const f of files) {
  const xml = readFileSync(join(dir, f), "utf8");
  const classRe = /<class\b[^>]*\bfilename="([^"]+)"[^>]*>([\s\S]*?)<\/class>/g;
  let m;
  while ((m = classRe.exec(xml))) {
    const file = m[1].replace(/\\/g, "/");
    // Se excluyen las migraciones de EF Core (codigo generado, igual que Sonar y el TP4).
    if (/\/Migrations\//.test(file)) continue;
    const body = m[2];
    const lineRe = /<line\b([^>]*?)\/?>/g;
    let lm;
    while ((lm = lineRe.exec(body))) {
      const attrs = lm[1];
      const num = /number="(\d+)"/.exec(attrs);
      if (!num) continue;
      const hits = /hits="(\d+)"/.exec(attrs);
      const cc = /condition-coverage="([^"]+)"/.exec(attrs);
      let a = 0, b = 0;
      if (cc) {
        const mm = /\((\d+)\/(\d+)\)/.exec(cc[1]);
        if (mm) { a = Number(mm[1]); b = Number(mm[2]); }
      }
      const key = `${file}::${num[1]}`;
      const prev = merged.get(key) || { hits: 0, a: 0, b: 0 };
      merged.set(key, {
        hits: Math.max(prev.hits, hits ? Number(hits[1]) : 0),
        a: Math.max(prev.a, a),
        b: Math.max(prev.b, b),
      });
    }
  }
  parsed++;
}

const asm = {}; // assembly -> { lines, linesCov, cond, condCov }
let lines = 0, linesCov = 0, cond = 0, condCov = 0;
for (const [key, v] of merged) {
  const file = key.split("::")[0];
  const assembly = file.split("/")[0];
  const a = (asm[assembly] ||= { lines: 0, linesCov: 0, cond: 0, condCov: 0 });
  lines++; a.lines++;
  if (v.hits > 0) { linesCov++; a.linesCov++; }
  cond += v.b; a.cond += v.b;
  condCov += Math.min(v.a, v.b); a.condCov += Math.min(v.a, v.b);
}

const pct = (x, y) => (y ? (x / y) * 100 : 0);
const composite = pct(linesCov + condCov, lines + cond);

const table = Object.entries(asm)
  .map(([name, a]) => ({
    assembly: name,
    lineas: `${a.linesCov}/${a.lines}`,
    coberturaLineas: +pct(a.linesCov, a.lines).toFixed(1),
    ramas: `${a.condCov}/${a.cond}`,
    coberturaRamas: +pct(a.condCov, a.cond).toFixed(1),
    compuesta: +pct(a.linesCov + a.condCov, a.lines + a.cond).toFixed(1),
  }))
  .sort((x, y) => y.compuesta - x.compuesta);

const result = {
  generadoEn: new Date().toISOString(),
  formula: "(lineas cubiertas + condiciones cubiertas) / (total lineas + total condiciones)",
  reportes: files,
  lineas: { cubiertas: linesCov, total: lines, porcentaje: +pct(linesCov, lines).toFixed(2) },
  condiciones: { cubiertas: condCov, total: cond, porcentaje: +pct(condCov, cond).toFixed(2) },
  compuesta: +composite.toFixed(2),
  porEnsamblado: table,
};

writeFileSync(join(root, "docs", "metrics", "coverage.json"), JSON.stringify(result, null, 2));

console.log(`Reportes: ${parsed} (${files.join(", ")})`);
console.log(`Lineas     : ${linesCov}/${lines} (${result.lineas.porcentaje} %)`);
console.log(`Condiciones: ${condCov}/${cond} (${result.condiciones.porcentaje} %)`);
console.log(`COMPUESTA  : ${result.compuesta} %`);
console.table(table);
