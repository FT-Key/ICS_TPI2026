// Genera las evidencias graficas del TP5 (Eje 1, 2 y 3) a partir de los
// snapshots JSON/CSV generados por dora.ps1, trello.ps1 y CodeMetrics.
// Salida: docs/img/tp5/*.svg (SVG puro, sin dependencias).
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { join } from "node:path";

const root = process.cwd();
const outDir = join(root, "docs", "img", "tp5");
mkdirSync(outDir, { recursive: true });

const stripBom = (s) => s.replace(/^\uFEFF/, "");
const dora = JSON.parse(stripBom(readFileSync(join(root, "docs", "metrics", "dora.json"), "utf8")));
const trello = JSON.parse(stripBom(readFileSync(join(root, "docs", "metrics", "trello.json"), "utf8")));
const csv = readFileSync(join(root, "docs", "metrics", "complexity.csv"), "utf8").trim().split(/\r?\n/);
const header = csv.shift().split(",");
const methods = csv.map((l) => {
  const c = l.split(",");
  return Object.fromEntries(header.map((h, i) => [h, c[i]]));
});

const PAL = {
  ink: "#1f2937", sub: "#6b7280", grid: "#e5e7eb",
  blue: "#2563eb", green: "#16a34a", amber: "#d97706", red: "#dc2626",
  blueL: "#93c5fd", greenL: "#86efac",
};

const esc = (s) => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
const n = (v, d = 1) => Number(v).toFixed(d).replace(".", ",");

function svg(w, h, body) {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" font-family="Segoe UI, Arial, sans-serif">${body}</svg>`;
}
function txt(x, y, s, o = {}) {
  const { size = 12, fill = PAL.ink, anchor = "start", weight = "normal" } = o;
  return `<text x="${x}" y="${y}" font-size="${size}" fill="${fill}" text-anchor="${anchor}" font-weight="${weight}">${esc(s)}</text>`;
}
function rect(x, y, w, h, fill, extra = "") {
  return `<rect x="${x}" y="${y}" width="${Math.max(0, w)}" height="${Math.max(0, h)}" fill="${fill}" ${extra}/>`;
}
function line(x1, y1, x2, y2, color = PAL.grid, dash = "") {
  return `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${color}" stroke-width="1" ${dash ? `stroke-dasharray="${dash}"` : ""}/>`;
}

// --- 1. Velocity por sprint -------------------------------------------------
function velocityChart() {
  const W = 720, H = 420, m = { t: 60, r: 30, b: 90, l: 60 };
  const iw = W - m.l - m.r, ih = H - m.t - m.b;
  const rows = trello.velocity; // Sprint 1..3 (o los que existan)
  const maxSP = Math.max(10, ...rows.map((r) => Math.max(r.spComprometidos, r.spCompletados)));
  const y = (v) => m.t + ih - (v / maxSP) * ih;
  let b = txt(W / 2, 30, "Velocity por sprint — SP comprometidos vs. completados", { size: 16, anchor: "middle", weight: "bold" });
  b += txt(W / 2, 46, "Fuente: docs/metrics/trello.json — Sprints 1 a 4 (estimación Scrum Poker)", { size: 11, fill: PAL.sub, anchor: "middle" });
  // eje y + grid
  for (let i = 0; i <= 5; i++) {
    const v = (maxSP / 5) * i;
    b += line(m.l, y(v), m.l + iw, y(v));
    b += txt(m.l - 8, y(v) + 4, String(Math.round(v)), { size: 11, fill: PAL.sub, anchor: "end" });
  }
  const slot = iw / rows.length;
  rows.forEach((r, i) => {
    const cx = m.l + slot * i + slot / 2;
    const bw = Math.min(46, slot / 3.2);
    const xc = cx - bw - 4, xd = cx + 4;
    b += rect(xc, y(r.spComprometidos), bw, y(0) - y(r.spComprometidos), PAL.blue);
    b += rect(xd, y(r.spCompletados), bw, y(0) - y(r.spCompletados), PAL.green);
    b += txt(cx, y(0) + 18, r.sprint, { size: 12, anchor: "middle", weight: "bold" });
    if (r.spComprometidos === 0) {
      b += txt(cx, y(0) + 34, "sin SP", { size: 11, fill: PAL.amber, anchor: "middle" });
      b += txt(cx, y(0) + 48, `${r.tarjetas} tarjetas`, { size: 10, fill: PAL.sub, anchor: "middle" });
    } else {
      b += txt(xc + bw / 2, y(r.spComprometidos) - 6, String(r.spComprometidos), { size: 11, fill: PAL.blue, anchor: "middle", weight: "bold" });
      b += txt(xd + bw / 2, y(r.spCompletados) - 6, String(r.spCompletados), { size: 11, fill: PAL.green, anchor: "middle", weight: "bold" });
      if (r.spCompletados === 0) {
        b += txt(cx, y(0) + 34, "en curso", { size: 11, fill: PAL.amber, anchor: "middle" });
      } else {
        b += txt(cx, y(0) + 34, `ratio ${String(r.ratioCumplimiento).replace(".", ",")} %`, { size: 11, fill: PAL.ink, anchor: "middle" });
      }
    }
  });
  // leyenda
  const ly = H - 16;
  b += rect(m.l, ly - 11, 14, 14, PAL.blue) + txt(m.l + 20, ly, "Comprometidos (planificados)", { size: 11 });
  b += rect(m.l + 170, ly - 11, 14, 14, PAL.green) + txt(m.l + 190, ly, "Completados (Done)", { size: 11 });
  return svg(W, H, b);
}

// --- 2. Lead time por tarjeta ----------------------------------------------
function leadTimeChart() {
  const done = trello.tarjetas.filter((t) => t.sprint && t.leadHoras != null).sort((a, b) => a.leadHoras - b.leadHoras);
  const sc = trello.sinCierreEnBloque || {};
  const W = 820, H = 110 + done.length * 20, m = { t: 100, r: 150, b: 40, l: 250 };
  const iw = W - m.l - m.r;
  const maxH = Math.max(...done.map((t) => t.leadHoras), 1);
  const y = (v) => m.l + (v / maxH) * iw;
  let b = txt(m.l, 30, "Lead Time por tarjeta (creación → Done) — horas", { size: 16, weight: "bold" });
  b += txt(m.l, 46, `N=${trello.leadTime.muestra} · mediana ${n(trello.leadTime.medianaHs)} h · media ${n(trello.leadTime.mediaHs)} h`, { size: 11, fill: PAL.sub });
  // Leyenda de las dos lecturas: total del tablero y proceso sin el cierre en bloque.
  b += line(m.l, 60, m.l + 26, 60, PAL.red, "4 3");
  b += txt(m.l + 34, 64, `mediana total: ${n(trello.leadTime.medianaHs)} h (N=${trello.leadTime.muestra})`, { size: 10, fill: PAL.red });
  b += line(m.l, 76, m.l + 26, 76, PAL.ink, "2 3");
  b += txt(m.l + 34, 80, sc.muestra ? `mediana sin Sprint 4: ${n(sc.leadMedianaHs)} h (N=${sc.muestra})` : "", { size: 10, fill: PAL.ink });
  if (trello.leadTime.medianaHs != null) {
    const mx = y(trello.leadTime.medianaHs);
    b += line(mx, m.t - 10, mx, m.t + done.length * 20, PAL.red, "4 3");
  }
  if (sc.leadMedianaHs != null) {
    const sx = y(sc.leadMedianaHs);
    b += line(sx, m.t - 10, sx, m.t + done.length * 20, PAL.ink, "2 3");
  }
  done.forEach((t, i) => {
    const ty = m.t + i * 20;
    const color = t.ratioCalidad > 40 ? PAL.amber : PAL.blue;
    b += rect(m.l, ty + 2, y(t.leadHoras) - m.l, 14, color);
    const name = t.tarjeta.length > 34 ? t.tarjeta.slice(0, 31) + "…" : t.tarjeta;
    b += txt(m.l - 8, ty + 13, name, { size: 10, anchor: "end" });
    b += txt(y(t.leadHoras) + 6, ty + 13, `${n(t.leadHoras)} h`, { size: 10, fill: PAL.sub });
  });
  return svg(W, H, b);
}

// --- 3. Ratio Review+QA por tarjeta ----------------------------------------
function reviewQaChart() {
  const done = trello.tarjetas.filter((t) => t.sprint && t.ratioCalidad != null).sort((a, b) => b.ratioCalidad - a.ratioCalidad);
  const W = 820, H = 90 + done.length * 20, m = { t: 80, r: 120, b: 30, l: 250 };
  const iw = W - m.l - m.r;
  const max = Math.max(100, ...done.map((t) => t.ratioCalidad));
  const y = (v) => m.l + (v / max) * iw;
  let b = txt(m.l, 26, "Permanencia en Review + QA sobre el cycle time (%)", { size: 16, weight: "bold" });
  const sc = trello.sinCierreEnBloque || {};
  const ref = sc.muestra ? ` · sin Sprint 4: ${n(sc.ratioMedio)} % (N=${sc.muestra})` : "";
  b += txt(m.l, 42, `N=${trello.calidad.muestra} · ratio medio ${n(trello.calidad.ratioMedio)} %${ref} · umbral 40 %`, { size: 11, fill: PAL.sub });
  // umbral 40%
  const tx = y(40);
  b += line(tx, m.t - 10, tx, m.t + done.length * 20, PAL.red, "4 3");
  b += txt(tx + 4, m.t - 14, "umbral 40 %", { size: 10, fill: PAL.red });
  done.forEach((t, i) => {
    const ty = m.t + i * 20;
    const over = t.ratioCalidad > 40;
    b += rect(m.l, ty + 2, y(t.ratioCalidad) - m.l, 14, over ? PAL.red : PAL.green);
    const name = t.tarjeta.length > 34 ? t.tarjeta.slice(0, 31) + "…" : t.tarjeta;
    b += txt(m.l - 8, ty + 13, name, { size: 10, anchor: "end" });
    b += txt(y(t.ratioCalidad) + 6, ty + 13, `${n(t.ratioCalidad)} %`, { size: 10, fill: PAL.sub });
  });
  return svg(W, H, b);
}

// --- 4. Top 5 complejidad ---------------------------------------------------
function complexityChart() {
  const top = [...methods].sort((a, b) => Number(b.cc) - Number(a.cc)).slice(0, 5);
  const W = 820, H = 410, m = { t: 70, r: 30, b: 130, l: 60 };
  const iw = W - m.l - m.r, ih = H - m.t - m.b;
  const max = Math.max(10, ...top.map((t) => Math.max(Number(t.cc), Number(t.cognitiva))));
  const y = (v) => m.t + ih - (v / max) * ih;
  let b = txt(W / 2, 28, "Top 5 métodos por complejidad — ciclomática (McCabe) vs. cognitiva", { size: 15, anchor: "middle", weight: "bold" });
  b += txt(W / 2, 44, "Medido con Roslyn sobre el backend (tools/CodeMetrics)", { size: 11, fill: PAL.sub, anchor: "middle" });
  for (let i = 0; i <= 4; i++) {
    const v = (max / 4) * i;
    b += line(m.l, y(v), m.l + iw, y(v));
    b += txt(m.l - 8, y(v) + 4, String(Math.round(v)), { size: 11, fill: PAL.sub, anchor: "end" });
  }
  const slot = iw / top.length;
  top.forEach((t, i) => {
    const cx = m.l + slot * i + slot / 2;
    const bw = Math.min(40, slot / 3);
    const xc = cx - bw - 4, xd = cx + 4;
    b += rect(xc, y(Number(t.cc)), bw, y(0) - y(Number(t.cc)), PAL.blue);
    b += rect(xd, y(Number(t.cognitiva)), bw, y(0) - y(Number(t.cognitiva)), PAL.amber);
    b += txt(xc + bw / 2, y(Number(t.cc)) - 5, t.cc, { size: 11, fill: PAL.blue, anchor: "middle", weight: "bold" });
    b += txt(xd + bw / 2, y(Number(t.cognitiva)) - 5, t.cognitiva, { size: 11, fill: PAL.amber, anchor: "middle", weight: "bold" });
    // nombre rotado
    const label = `${t.clase}.${t.metodo}`;
    const short = label.length > 22 ? label.slice(0, 20) + "…" : label;
    b += txt(cx, y(0) + 16, short, { size: 10, anchor: "end" }).replace(
      "<text ",
      `<text transform="rotate(-35 ${cx} ${y(0) + 16})" `
    );
  });
  const ly = H - 16;
  b += rect(m.l, ly - 11, 14, 14, PAL.blue) + txt(m.l + 20, ly, "Ciclomática (testeabilidad)", { size: 11 });
  b += rect(m.l + 190, ly - 11, 14, 14, PAL.amber) + txt(m.l + 210, ly, "Cognitiva (mantenibilidad)", { size: 11 });
  return svg(W, H, b);
}

// --- 5. DORA resumen --------------------------------------------------------
function doraChart() {
  const W = 760, H = 220;
  const df = dora.deploymentFrequency, clt = dora.changeLeadTime, mt = dora.timeToRestore, cfr = dora.changeFailureRate;
  const items = [
    { label: "Deployment Frequency", value: `${n(df.porSemana, 2)}/sem`, sub: df.categoria, color: PAL.blue },
    { label: "Change Lead Time (mediana)", value: `${n(clt.medianaHs, 2)} h`, sub: `N=${clt.muestra}`, color: PAL.green },
    { label: "MTTR main / PR (mediana)", value: `${n(mt.main.medianaHs * 60, 0)} / ${n(mt.pullRequest.medianaHs * 60, 0)} min`, sub: `N=${mt.main.muestra} / ${mt.pullRequest.muestra}`, color: PAL.amber },
    { label: "CFR proxy (deploys fallidos)", value: `${n(cfr.porcentaje, 1)} %`, sub: `${cfr.fallidos}/${cfr.total} deploys`, color: PAL.red },
  ];
  const cw = (W - 40) / 4;
  let b = txt(W / 2, 28, "Métricas DORA — historial de GitHub Actions", { size: 16, anchor: "middle", weight: "bold" });
  b += txt(W / 2, 44, `Ventana: ${df.primerDeploy} → hoy (${df.ventanaObservacionDias} días)`, { size: 11, fill: PAL.sub, anchor: "middle" });
  items.forEach((it, i) => {
    const x = 20 + i * cw;
    b += rect(x + 4, 60, cw - 12, 130, "#f9fafb", `stroke="${PAL.grid}" rx="8"`);
    b += rect(x + 4, 60, 5, 130, it.color, 'rx="2"');
    const cxm = x + 4 + (cw - 12) / 2;
    b += txt(cxm, 90, it.label, { size: 10, fill: PAL.sub, anchor: "middle" });
    b += txt(cxm, 130, it.value, { size: 20, fill: it.color, anchor: "middle", weight: "bold" });
    b += txt(cxm, 155, it.sub, { size: 10, fill: PAL.sub, anchor: "middle" });
  });
  return svg(W, H, b);
}

writeFileSync(join(outDir, "velocity.svg"), velocityChart());
writeFileSync(join(outDir, "leadtime.svg"), leadTimeChart());
writeFileSync(join(outDir, "review-qa.svg"), reviewQaChart());
writeFileSync(join(outDir, "complexity.svg"), complexityChart());
writeFileSync(join(outDir, "dora.svg"), doraChart());
console.log("SVG generados en docs/img/tp5/");
