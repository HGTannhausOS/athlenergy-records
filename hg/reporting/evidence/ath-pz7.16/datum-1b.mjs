// critical 1b: SpielReferenzEinstellungen – alte Datumspruefung gegen istKalenderdatum.
// istKalenderdatum und addDays woertlich aus be7f0a7 (lib/training/einheitDatum, lib/kalender).
function dayNumber(iso) { const [y, m, d] = iso.split("-").map(Number); return Math.floor(Date.UTC(y, m - 1, d) / 86_400_000); }
function fromDayNumber(n) { const d = new Date(n * 86_400_000); return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, "0")}-${String(d.getUTCDate()).padStart(2, "0")}`; }
const addDays = (iso, n) => fromDayNumber(dayNumber(iso) + n);
const neu = (s) => typeof s === "string" && /^\d{4}-\d{2}-\d{2}$/.test(s) && addDays(s, 0) === s;
const alt = (t) => /^\d{4}-\d{2}-\d{2}$/.test(t) && !Number.isNaN(new Date(`${t}T12:00:00Z`).getTime()) && new Date(`${t}T12:00:00Z`).toISOString().slice(0, 10) === t;
let n = 0, ab = 0; const bsp = []; const jahre = new Set();
for (let y = 0; y <= 9999; y += (y < 120 || (y > 1890 && y < 2110) ? 1 : 37)) for (let m = 0; m <= 13; m++) for (let d = 0; d <= 32; d++) {
  const s = `${String(y).padStart(4, "0")}-${String(m).padStart(2, "0")}-${String(d).padStart(2, "0")}`;
  n++; if (alt(s) !== neu(s)) { ab++; jahre.add(y); if (bsp.length < 4 || y >= 100) bsp.length < 8 && bsp.push(`${s} alt=${alt(s)} neu=${neu(s)}`); }
}
let ab1900 = 0;
for (let y = 1900; y <= 2100; y++) for (let m = 0; m <= 13; m++) for (let d = 0; d <= 32; d++) {
  const s = `${y}-${String(m).padStart(2, "0")}-${String(d).padStart(2, "0")}`; if (alt(s) !== neu(s)) ab1900++;
}
console.log(`${n} Zeichenketten, ${ab} Abweichungen; davon Jahre 1900-2100: ${ab1900}`);
console.log(bsp.join("\n"));
const js = [...jahre];
console.log(`Jahre mit Abweichung: ${js.length}, kleinstes ${Math.min(...js)}, groesstes ${Math.max(...js)}`);
