// Baut eine Kette fuer psql (Kopie von evidence/ath-6k8/kette.mjs, Katalog aus diesem Ordner): alles in
// EINER Transaktion, am Ende rollback.
//   node kette.mjs <repo> <aus.sql> <schritt> ...
// Schritte:
//   <datei.sql>        Migration/Rueckweg ohne eigenes begin;/commit; (muss durchlaufen)
//   @sql:<text>        freies SQL (muss durchlaufen)
//   @kat:<name>        Katalog-Fingerabdruck, jede Zeile mit "KAT-<name>|" vorn
//   @s1:<name>         Schritt-1-Abfrage, WOERTLICH aus docs/grosses-update.md
//                      (Block nach <!-- abfrage: schritt-1 -->), Zeilen "S1-<name>|nr|t/f"
//   @abbruch:<datei>   Datei, die ABBRECHEN soll: in einem Sicherungspunkt mit
//                      ON_ERROR_STOP 0; danach zurueck zum Sicherungspunkt.
//                      "ABBRUCH-PROBE NICHT abgebrochen" erscheint nur, wenn
//                      sie durchlief.
// Aendert die Quelldateien nicht.
import { readFileSync, writeFileSync } from "node:fs";
const D = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-a3f/storage";
const [repo, aus, ...schritte] = process.argv.slice(2);
const ohneTx = (s) => {
  const z = s.split("\n");
  const b = z.findIndex((l) => l.trim() === "begin;");
  let c = -1; for (let i = z.length - 1; i >= 0; i--) if (z[i].trim() === "commit;") { c = i; break; }
  if (b < 0 && c < 0) return s;
  if (b < 0 || c < 0) throw new Error("nur begin; oder nur commit; gefunden");
  z[b] = "-- (begin entfernt)"; z[c] = "-- (commit entfernt)";
  return z.join("\n");
};
const kat = readFileSync(`${D}/katalog.sql`, "utf8")
  .split("\n").filter((l) => !l.startsWith("--")).join("\n")
  .trim().replace(/;$/, "").replace(/\norder by 1$/, "");
const doc = readFileSync(`${repo}/docs/grosses-update.md`, "utf8");
const m = doc.match(/<!-- abfrage: schritt-1 -->\n```sql\n([\s\S]*?)\n```/);
if (!m) throw new Error("Schritt-1-Block nicht gefunden");
const s1 = m[1].trim().replace(/;$/, "");
const teile = ["\\set ON_ERROR_STOP 1", "begin;"];
let n = 0;
for (const s of schritte) {
  if (s.startsWith("@kat:")) {
    const name = s.slice(5);
    // 0155 setzt search_path lokal; vor jedem Fingerabdruck zurueck auf den
    // Sitzungsstandard (wie p2-kette.mjs).
    teile.push(`\\echo '=== Katalog ${name}'`, "set local search_path to default;", `select 'KAT-${name}|' || replace(x, E'\\n', ' ~ ') from (\n${kat}\n) k(x) order by 1;`);
  } else if (s.startsWith("@s1:")) {
    const name = s.slice(4);
    teile.push(`\\echo '=== Schritt 1 ${name}'`, "set local search_path to default;", `select 'S1-${name}|' || q.migration || '|' || q.da from (\n${s1}\n) q;`);
  } else if (s.startsWith("@doc:")) {
    // Ein Abfrageblock des Fahrplans woertlich: <!-- abfrage: <name> -->
    const name = s.slice(5);
    const esc = name.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    const b = doc.match(new RegExp(`<!-- abfrage: ${esc} -->\\n\`\`\`sql\\n([\\s\\S]*?)\\n\`\`\``));
    if (!b) throw new Error(`Abfrage ${name} nicht im Fahrplan`);
    teile.push(`\\echo '=== Fahrplan-Abfrage ${name}'`, "set local search_path to default;", b[1]);
  } else if (s.startsWith("@sql:")) {
    teile.push(`\\echo '=== SQL'`, s.slice(5));
  } else if (s.startsWith("@abbruch:")) {
    const d = s.slice(9); n++;
    teile.push(`\\echo '=== ABBRUCH-PROBE ${d.split("/").pop()}'`, `savepoint abbruch_${n};`, "\\set ON_ERROR_STOP 0",
      ohneTx(readFileSync(d, "utf8")),
      `select 'ABBRUCH-PROBE NICHT abgebrochen: ${d.split("/").pop()} lief durch';`,
      `rollback to savepoint abbruch_${n};`, "\\set ON_ERROR_STOP 1",
      `select 'ABBRUCH-PROBE zurueck am Sicherungspunkt ${n}';`);
  } else {
    teile.push(`\\echo '=== ${s.split("/").pop()}'`, ohneTx(readFileSync(s, "utf8")));
  }
}
teile.push("rollback;", "\\echo '=== zurueckgerollt'");
writeFileSync(aus, teile.join("\n"));
console.log(`${aus}: ${schritte.length} Schritte`);
