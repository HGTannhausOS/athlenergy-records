// Probe in EINER Transaktion, die zurueckgerollt wird (lokal, docker exec,
// keine URL). Teile, in dieser Reihenfolge ausgefuehrt:
//   datei:<pfad>      SQL-Datei; Zeilen, die genau „begin;“ oder „commit;“
//                     sind, fallen weg (die Transaktion ist die der Probe)
//   sql:<text>        SQL
//   abzug:<name>      Rechte-Abzug (rechte-abzug.sql) in temp table <name>
//   diff:<a>:<b>      Zeilen nur in a (WEG) und nur in b (NEU), mit Zahl
//   echo:<text>       Marke in der Ausgabe
// Am Ende immer rollback. Bricht ein Teil ab (ON_ERROR_STOP), endet psql, und
// die Transaktion ist ebenfalls verworfen. Ausgabe: stdout und stderr
// (NOTICE, ERROR) zusammen, dazu der Exitcode.
// Aufruf: node probe.mjs <teil> [<teil> …]
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const hier = import.meta.dirname;
const abzugSql = readFileSync(join(hier, "rechte-abzug.sql"), "utf8")
  .replace(/^set search_path = pg_catalog;\n/m, "")
  .replace(/order by 1;\s*$/, "");
const teile = process.argv.slice(2).map((t) => {
  const [art, ...rest] = t.split(":");
  const wert = rest.join(":");
  if (art === "datei") {
    return readFileSync(wert, "utf8").split("\n").filter((z) => z.trim() !== "begin;" && z.trim() !== "commit;").join("\n");
  }
  if (art === "sql") return wert;
  if (art === "echo") return `\\echo ===== ${wert}`;
  if (art === "abzug") return `set local search_path = pg_catalog, pg_temp;\ncreate temp table ${wert} as ${abzugSql};\nselect '${wert}: ' || count(*) || ' Zeilen' from ${wert};`;
  if (art === "diff") {
    const [a, b] = wert.split(":");
    return `select 'diff ${a} -> ${b}: weg ' || (select count(*) from (select z from ${a} except select z from ${b}) x)
       || ', neu ' || (select count(*) from (select z from ${b} except select z from ${a}) x);
select 'WEG ' || z from (select z from ${a} except select z from ${b}) x order by 1 limit 60;
select 'NEU ' || z from (select z from ${b} except select z from ${a}) x order by 1 limit 60;`;
  }
  throw new Error(`unbekannter Teil: ${t}`);
});
const sql = `begin;\n${teile.join("\n")}\nrollback;\n`;
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1"],
  { input: sql, encoding: "utf8", maxBuffer: 256 * 1024 * 1024 });
process.stdout.write(r.stdout);
process.stdout.write(r.stderr.replace(/^psql:<stdin>:\d+: /gm, ""));
console.log(`EXIT ${r.status}`);
process.exit(r.status ?? 1);
