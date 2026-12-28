// Baut eine Kette fuer psql: alles in EINER Transaktion, am Ende rollback.
//   node p2-kette.mjs <aus.sql> <schritt> ...
// Schritte:
//   <datei.sql>        Migration/Rueckweg ohne eigenes begin;/commit; (muss durchlaufen)
//   @kat:<name>        Katalog-Fingerabdruck, jede Zeile mit "KAT-<name>|" vorn
//   @s1                Schritt-1-Abfrage aus dem Fahrplan (Zaehlzeile)
//   @abbruch:<datei>   Datei, die ABBRECHEN soll: in einem Sicherungspunkt mit
//                      ON_ERROR_STOP 0; danach zurueck zum Sicherungspunkt.
//                      Laeuft sie durch, bleibt ihre Wirkung NICHT stehen
//                      (zurueck zum Sicherungspunkt), aber die Ausgabe zeigt es:
//                      "ABBRUCH-PROBE ok" nur, wenn ihre Transaktion danach
//                      abgebrochen war.
// Aendert die Quelldateien nicht.
import { readFileSync, writeFileSync } from "node:fs";
const D = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pow/storage";
const [aus, ...schritte] = process.argv.slice(2);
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
const s1 = readFileSync(`${D}/p2-schritt-1-kurz.sql`, "utf8");
const teile = ["\\set ON_ERROR_STOP 1", "begin;"];
let n = 0;
for (const s of schritte) {
  if (s.startsWith("@kat:")) {
    const name = s.slice(5);
    // 0155 setzt search_path lokal (pg_catalog, pg_temp); dann schriebe
    // regprocedure/pg_policies jeden Namen mit "public." und der Vergleich
    // saehe 233 Scheinunterschiede. Vor jedem Fingerabdruck zurueck auf den
    // Sitzungsstandard (wie bei Katalog A).
    teile.push(`\\echo '=== Katalog ${name}'`, "set local search_path to default;", `select 'KAT-${name}|' || replace(x, E'\\n', ' ~ ') from (\n${kat}\n) k(x) order by 1;`);
  } else if (s === "@s1") {
    teile.push(`\\echo '=== Schritt 1'`, s1);
  } else if (s.startsWith("@abbruch:")) {
    const d = s.slice(9); n++;
    teile.push(`\\echo '=== ABBRUCH-PROBE ${d.split("/").pop()}'`, `savepoint abbruch_${n};`, "\\set ON_ERROR_STOP 0",
      ohneTx(readFileSync(d, "utf8")),
      // In einer abgebrochenen Transaktion scheitert jede Anweisung; laeuft die
      // Datei durch, gelingt diese Zeile und meldet es.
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
