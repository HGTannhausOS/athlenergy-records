// Baut eine Kette als EINE zurueckgerollte Transaktion. Jede Datei wird ohne ihr
// eigenes begin;/commit; eingefuegt (genau je eine solche Zeile, sonst Abbruch).
// Schritte: "f:<pfad>" = Datei, "s:<sql>" = SQL, "q:<pfad>" = Abfrage-Datei aus
// abfragen-ziehen.mjs (ohne ihr begin/rollback).
//   node kette-bauen.mjs <ziel.sql> <schritt> ...
import { readFileSync, writeFileSync } from "node:fs";
const [ziel, ...schritte] = process.argv.slice(2);
let out = "\\set ON_ERROR_STOP 1\nbegin;\n";
for (const s of schritte) {
  const art = s.slice(0, 2), rest = s.slice(2);
  if (art === "s:") { out += `${rest}\n`; continue; }
  const zeilen = readFileSync(rest, "utf8").split("\n");
  const anfang = art === "q:" ? /^begin;$/ : /^begin;$/;
  const ende = art === "q:" ? /^rollback;$/ : /^commit;$/;
  const nb = zeilen.filter((z) => anfang.test(z.trim())).length;
  const nc = zeilen.filter((z) => ende.test(z.trim())).length;
  const andere = zeilen.filter((z) => /^\s*(commit|rollback|end)\s*;\s*$/i.test(z) && !ende.test(z.trim())).length;
  const soll = art === "r:" ? 0 : 1;
  if (art === "r:" && zeilen.some((z) => /^\s*(begin|commit|rollback)\s*;/i.test(z))) { console.error(`${rest}: Transaktionsbefehl in roher Datei`); process.exit(1); }
  if (art !== "r:" && (nb !== soll || nc !== soll)) { console.error(`${rest}: begin ${nb}, ende ${nc}`); process.exit(1); }
  out += `\\echo ===== ${rest.split("/").pop()}\n` + zeilen.filter((z) => !anfang.test(z.trim()) && !ende.test(z.trim())).join("\n") + "\n";
  console.log(`${rest.split("/").pop()}: ${zeilen.length} Zeilen, andere end/commit-Zeilen (in Rumpf): ${andere}`);
}
out += "rollback;\n";
writeFileSync(ziel, out);
