// Zaehlt die Formen, in denen src/ "heute" bildet (critical, Planpruefung ath-pz7.16).
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const dateien = [];
const lauf = (d) => {
  for (const n of readdirSync(d)) {
    const p = join(d, n);
    if (statSync(p).isDirectory()) lauf(p);
    else if (/\.(ts|tsx)$/.test(n)) dateien.push(p);
  }
};
lauf(join(root, "src"));

const muster = {
  "new Date().toISOString().slice(0, 10)": /new Date\(\)\.toISOString\(\)\.slice\(0, ?10\)/g,
  "<var>.toISOString().slice(0, 10) (alle)": /\.toISOString\(\)\.slice\(0, ?10\)/g,
  "dateKey(new Date())": /dateKey\(new Date\(\)\)/g,
  "todayISO()": /todayISO\(\)/g,
  "Parameter-Vorgabe = new Date()": /:\s*Date\s*=\s*new Date\(\)/g,
  "toLocale*String( ohne timeZone": /toLocale(Date|Time)?String\(/g,
  "new Date() insgesamt": /new Date\(\)/g,
};
const erg = {};
for (const [name, re] of Object.entries(muster)) {
  let n = 0;
  const orte = [];
  for (const f of dateien) {
    const t = readFileSync(f, "utf8");
    const m = t.match(re);
    if (m) {
      n += m.length;
      orte.push(`${f.slice(root.length + 1)}:${m.length}`);
    }
  }
  erg[name] = { n, dateien: orte.length, orte };
}
for (const [k, v] of Object.entries(erg)) {
  console.log(`${k}: ${v.n} Treffer in ${v.dateien} Dateien`);
  if (process.argv[3] === "-v") for (const o of v.orte) console.log("   " + o);
}
