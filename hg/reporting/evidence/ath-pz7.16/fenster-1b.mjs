// critical 1b, ath-pz7.16: jedes geaenderte Fenster mit altem und neuem Ausdruck
// nachrechnen, je Zeitpunkt (alle 30 min) an 8 Tagen: Winter, Sommer, beide
// Umstellungswochenenden (Sa, So, Mo). Laeuft sich selbst unter TZ=UTC und
// TZ=Europe/Berlin. Die neuen Funktionen kommen aus dem echten Quelltext
// (transpiliert), die alten Ausdruecke stehen woertlich aus dem Diff.
import { createRequire } from "node:module";
import { execFileSync } from "node:child_process";
import { mkdtempSync, writeFileSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const ROOT = process.env.PROJEKT ?? process.cwd();
if (!process.argv[2]) {
  for (const tz of ["UTC", "Europe/Berlin"]) {
    const outp = execFileSync(process.execPath, [import.meta.filename, tz], {
      env: { ...process.env, TZ: tz },
      encoding: "utf8",
    });
    process.stdout.write(outp);
  }
  process.exit(0);
}

const req = createRequire(join(ROOT, "package.json"));
const ts = req("typescript");
const dir = mkdtempSync(join(tmpdir(), "fenster-1b-"));
for (const f of ["format", "kalender", "acwr", "week"]) {
  let src = readFileSync(join(ROOT, "src/lib", f + ".ts"), "utf8");
  src = src.replaceAll('"@/lib/', '"./');
  const js = ts.transpileModule(src, { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 } }).outputText;
  writeFileSync(join(dir, f + ".js"), js);
}
const r2 = createRequire(join(dir, "x.js"));
const F = r2("./format.js");
const K = r2("./kalender.js");
const A = r2("./acwr.js");
const W = r2("./week.js");

const RealDate = Date;
let NOW = 0;
class FakeDate extends RealDate {
  constructor(...a) {
    if (a.length === 0) super(NOW);
    else super(...a);
  }
  static now() {
    return NOW;
  }
}
globalThis.Date = FakeDate;

const dateKey = A.dateKey;
const parseDate = A.parseDate;

// ---- alte Ausdruecke, woertlich aus 632f1bd ----
const alt = {
  progress() {
    const today = new Date();
    const trendFrom = new Date(today);
    trendFrom.setDate(trendFrom.getDate() - 56);
    const loadFrom = new Date(today);
    loadFrom.setDate(loadFrom.getDate() - (56 + A.ACWR_RUECKBLICK_TAGE - 1));
    const tr = trend(trendFrom, A.acwrStichtag(today));
    return `load ${dateKey(loadFrom)} trend ${tr}`;
  },
  acwr() {
    const today = new Date();
    const from = new Date(today);
    from.setDate(from.getDate() - 34);
    return `${A.acwrLadebeginn(today)} ${dateKey(from)} ${dateKey(A.acwrStichtag(today))}`;
  },
  kader() {
    const today = new Date();
    return `${A.acwrLadebeginn(today)} ${dateKey(today)} ${dateKey(A.acwrStichtag(today))}`;
  },
  validierung() {
    const ad = (b, n) => { const d = new Date(b); d.setDate(d.getDate() + n); return d; };
    const winFrom = ad(new Date(), -180);
    const dataFrom = ad(new Date(), -(180 + 28));
    return `${dateKey(winFrom)} ${dateKey(dataFrom)} ${dateKey(ad(winFrom, -7))} ${A.acwrLadebeginnFuer(ad(winFrom, -1))} ${dateKey(new Date())}`;
  },
  cmj(n) {
    const from = new Date();
    from.setDate(from.getDate() - n);
    return dateKey(from);
  },
  trackerDaten() {
    const from = new Date();
    from.setDate(from.getDate() - 120);
    return from.toISOString().slice(0, 10);
  },
  uebersicht() {
    const todayK = dateKey(new Date());
    const now = new Date();
    const dow = (now.getDay() + 6) % 7;
    const monday = new Date(now);
    monday.setDate(now.getDate() - dow);
    const firstMonday = new Date(monday);
    firstMonday.setDate(monday.getDate() - 7 * (8 - 1));
    const wochen = [];
    for (let i = 0; i < 8; i++) {
      const m = new Date(firstMonday);
      m.setDate(firstMonday.getDate() + i * 7);
      const end = new Date(m);
      end.setDate(m.getDate() + 6);
      wochen.push(dateKey(m) + ".." + dateKey(end));
    }
    return `${todayK} ${dateKey(firstMonday)}..${dateKey(now)} ${wochen.join(",")}`;
  },
  wellness() {
    const days = [];
    for (let i = 14 - 1; i >= 0; i--) { const d = new Date(); d.setDate(d.getDate() - i); days.push(dateKey(d)); }
    return `${dateKey(new Date())} ${days[0]}..${days.at(-1)} n=${days.length}`;
  },
  md(log) {
    const dayNum = (dt) => Math.floor(Date.UTC(dt.getFullYear(), dt.getMonth(), dt.getDate()) / 86400000);
    return String(Math.max(0, dayNum(new Date()) - dayNum(parseDate(log))));
  },
  fromK28() {
    return dateKey(new Date(Date.now() - 28 * 86400000));
  },
  cutoff(days) {
    const d = new Date();
    d.setDate(d.getDate() - days);
    return d.toISOString().slice(0, 10);
  },
  alterTage(iso) {
    const heute = new Date();
    const h = Date.UTC(heute.getFullYear(), heute.getMonth(), heute.getDate());
    return String(Math.round((h - Date.parse(`${iso}T00:00:00Z`)) / 86_400_000));
  },
  planEnd(s, w) {
    const d = new Date(s + "T00:00:00");
    d.setDate(d.getDate() + w * 7 - 1);
    return d.toISOString().slice(0, 10);
  },
  planListToday() { return new Date().toISOString().slice(0, 10); },
  blockCreate() { return W.mondayOfWeek(new Date().toLocaleDateString("sv-SE")); },
  vbgHalb() { const now = new Date(); return `${now.getFullYear()} ${now.getMonth() < 6 ? "H1" : "H2"}`; },
  wd() { return String(((new Date().getDay() + 6) % 7) + 1); },
  zeit() { return `${String(new Date().getHours()).padStart(2, "0")}:${String(new Date().getMinutes()).padStart(2, "0")}`; },
  physio() { const d = new Date(); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`; },
  jahr() { return String(new Date().getFullYear()); },
  wocheLive() { return String(W.currentWeekForPlan("2026-09-07", 52, new Date())); },
};

function trend(from, to) {
  const out = [];
  const cur = new Date(from);
  while (cur <= to) { out.push(dateKey(cur)); cur.setDate(cur.getDate() + 1); }
  return `${out[0]}..${out.at(-1)} n=${out.length}`;
}

// ---- neue Ausdruecke, woertlich aus be7f0a7 ----
const neu = {
  progress() {
    const today = parseDate(F.heuteBerlin());
    const trendFrom = new Date(today);
    trendFrom.setDate(trendFrom.getDate() - 56);
    const loadFrom = new Date(today);
    loadFrom.setDate(loadFrom.getDate() - (56 + A.ACWR_RUECKBLICK_TAGE - 1));
    const tr = trend(trendFrom, A.acwrStichtag(today));
    return `load ${dateKey(loadFrom)} trend ${tr}`;
  },
  acwr() {
    const today = parseDate(F.heuteBerlin());
    const from = new Date(today);
    from.setDate(from.getDate() - 34);
    return `${A.acwrLadebeginn(today)} ${dateKey(from)} ${dateKey(A.acwrStichtag(today))}`;
  },
  kader() {
    const today = parseDate(F.heuteBerlin());
    return `${A.acwrLadebeginn(today)} ${dateKey(today)} ${dateKey(A.acwrStichtag(today))}`;
  },
  validierung() {
    const ad = (b, n) => { const d = new Date(b); d.setDate(d.getDate() + n); return d; };
    const heuteTag = F.heuteBerlin();
    const winFrom = ad(parseDate(heuteTag), -180);
    const dataFrom = ad(parseDate(heuteTag), -(180 + 28));
    return `${dateKey(winFrom)} ${dateKey(dataFrom)} ${dateKey(ad(winFrom, -7))} ${A.acwrLadebeginnFuer(ad(winFrom, -1))} ${heuteTag}`;
  },
  cmj(n) { return K.addDays(F.heuteBerlin(), -n); },
  trackerDaten() { return K.addDays(F.heuteBerlin(), -120); },
  uebersicht() {
    const todayK = F.heuteBerlin();
    const firstMonday = K.addDays(K.mondayOf(todayK), -7 * (8 - 1));
    const wochen = [];
    for (let i = 0; i < 8; i++) { const mKey = K.addDays(firstMonday, i * 7); wochen.push(mKey + ".." + K.addDays(mKey, 6)); }
    return `${todayK} ${firstMonday}..${todayK} ${wochen.join(",")}`;
  },
  wellness() {
    const todayK = F.heuteBerlin();
    const days = [];
    for (let i = 14 - 1; i >= 0; i--) days.push(K.addDays(todayK, -i));
    return `${todayK} ${days[0]}..${days.at(-1)} n=${days.length}`;
  },
  md(log) { return String(Math.max(0, K.daysBetween(log, F.heuteBerlin()))); },
  fromK28() { return K.addDays(F.heuteBerlin(), -28); },
  cutoff(days) { return K.addDays(F.heuteBerlin(), -days); },
  alterTage(iso) { return String(K.daysBetween(iso, F.heuteBerlin())); },
  planEnd(s, w) { return K.addDays(s, w * 7 - 1); },
  planListToday() { return F.heuteBerlin(); },
  blockCreate() { return W.mondayOfWeek(F.heuteBerlin()); },
  vbgHalb() { const h = F.heuteBerlin(); return `${Number(h.slice(0, 4))} ${Number(h.slice(5, 7)) <= 6 ? "H1" : "H2"}`; },
  wd() { return String(K.weekdayOf(F.jetztBerlin().datum)); },
  zeit() { return F.jetztBerlin().uhrzeit; },
  physio() { return F.heuteBerlin(); },
  jahr() { return String(Number(F.heuteBerlin().slice(0, 4))); },
  wocheLive() { return String(W.currentWeekForPlan("2026-09-07", 52)); },
};

const FAELLE = [
  ["progress", []], ["acwr", []], ["kader", []], ["validierung", []],
  ["cmj", [28]], ["cmj", [42]], ["trackerDaten", []], ["uebersicht", []], ["wellness", []],
  ["md", ["__minus3"]], ["fromK28", []], ["cutoff", [7]], ["cutoff", [30]], ["cutoff", [90]], ["cutoff", [365]],
  ["alterTage", ["__minus10"]], ["planEnd", ["2026-12-28", 1]], ["planEnd", ["2026-07-13", 4]], ["planEnd", ["2027-03-22", 1]],
  ["planListToday", []], ["blockCreate", []], ["vbgHalb", []], ["wd", []], ["zeit", []], ["physio", []], ["jahr", []], ["wocheLive", []],
];

// Tage (Berliner Datum); je Tag alle 30 min ueber 00:00 UTC des Vortags .. 24:00 UTC
const TAGE = ["2027-01-15", "2026-07-15", "2027-03-27", "2027-03-28", "2027-03-29", "2026-10-24", "2026-10-25", "2026-10-26", "2026-12-31", "2027-01-01", "2026-06-30", "2026-07-01"];
const tz = process.argv[2];
const stats = new Map();
const beispiele = new Map();
for (const tag of TAGE) {
  const start = RealDate.parse(`${tag}T00:00:00Z`) - 3 * 3600_000;
  for (let t = start; t < start + 27 * 3600_000; t += 1800_000) {
    NOW = t;
    const berlin = F.heuteBerlin(new RealDate(t));
    if (berlin !== tag) continue; // nur Zeitpunkte, deren Berliner Tag `tag` ist
    const utcTag = new RealDate(t).toISOString().slice(0, 10);
    const tagsueber = utcTag === berlin; // Server in UTC: gleicher Kalendertag
    for (const [name, args0] of FAELLE) {
      const args = args0.map((a) => (a === "__minus3" ? K.addDays(berlin, -3) : a === "__minus10" ? K.addDays(berlin, -10) : a));
      const key = `${name}(${args0.join(",")})`;
      const o = alt[name](...args);
      const n = neu[name](...args);
      const s = stats.get(key) ?? { tag_gleich: 0, tag_ungleich: 0, nacht_gleich: 0, nacht_ungleich: 0 };
      const k = (tagsueber ? "tag_" : "nacht_") + (o === n ? "gleich" : "ungleich");
      s[k]++;
      stats.set(key, s);
      if (o !== n && !beispiele.has(key + k)) beispiele.set(key + k, `${new RealDate(t).toISOString()} alt=${o} | neu=${n}`);
    }
  }
}
console.log(`\n===== TZ=${tz} (tagsueber = UTC-Tag gleich Berliner Tag) =====`);
for (const [k, s] of stats) {
  console.log(`${k.padEnd(28)} tagsueber gleich ${s.tag_gleich} ungleich ${s.tag_ungleich} | nachts gleich ${s.nacht_gleich} ungleich ${s.nacht_ungleich}`);
}
console.log("--- Beispiele fuer Abweichungen ---");
for (const [k, v] of beispiele) console.log(`${k}: ${v}`);
