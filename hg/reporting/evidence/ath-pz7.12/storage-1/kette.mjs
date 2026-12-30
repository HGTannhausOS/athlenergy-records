// Ketten von Migrationen und Rueckwegen, jede in EINER Transaktion, die am
// Ende zurueckgerollt wird: Die Dateien verlieren dafuer ihr eigenes
// `begin;`/`commit;` (nur ganze Zeilen). Ausgabe: Meldungen (NOTICE), ein
// Abbruch mit seiner Meldung, und der Stand nach der Kette (Pruefabfrage
// 0175-C). Verbindung wie q.mjs, ohne sie zu drucken.
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
const wt = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz7-12-gruppen";
const hier = import.meta.dirname;
const quelle = readFileSync(`${wt}/scripts/sicherheit/angriffe.mjs`, "utf8");
const url = new URL(quelle.match(/new URL\("([^"]+)"\)/)[1]);
if (!["127.0.0.1", "localhost"].includes(url.hostname)) { console.error("nicht lokal"); process.exit(2); }
const env = {
  ...Object.fromEntries(Object.entries(process.env).filter(([k]) => !k.startsWith("PG"))),
  PGHOST: url.hostname, PGPORT: url.port, PGUSER: decodeURIComponent(url.username),
  PGPASSWORD: decodeURIComponent(url.password), PGDATABASE: url.pathname.slice(1),
};
const datei = {
  "0175": `${wt}/supabase/migrations/0175_gruppen_tage_setzen.sql`,
  "R0175": `${wt}/supabase/rueckweg/0175_rueckweg.sql`,
  "0158": `${wt}/supabase/migrations/0158_physio_plant_nicht.sql`,
  "R0158": `${wt}/supabase/rueckweg/0158_rueckweg.sql`,
  "0151": `${wt}/supabase/migrations/0151_tageswerte_einrichtung.sql`,
  "0155": `${wt}/supabase/migrations/0155_anon_ohne_rechte.sql`,
  "R0155": `${wt}/supabase/rueckweg/0155_rueckweg.sql`,
};
const ohneTx = (s) => s.split("\n").filter((z) => !/^\s*(begin|commit);\s*$/i.test(z)).join("\n");
const pruef = readFileSync(`${hier}/pruefabfrage-0175-c.sql`, "utf8");
const ketten = {
  K1: ["0175"],
  K9: ["R0175"],
  K10: ["R0175", "R0175"],
  K2: ["R0175", "R0175", "0175"],
  K3: ["0158"],
  K4: ["R0175", "0158", "0175"],
  K5: ["R0175", "R0158", "0175"],
  K6: ["R0158"],
  K7: ["R0175", "R0158", "0158", "0175"],
  K8: ["0151", "R0175", "0158", "0175"],
  K11: ["0155"],
  K12: ["R0155"],
  K13: ["R0155", "0155"],
};
const nur = process.argv.slice(2);
for (const [name, schritte] of Object.entries(ketten)) {
  if (nur.length && !nur.includes(name)) continue;
  const sql = `begin;\n${schritte.map((s) => `\\echo === ${s}\n${ohneTx(readFileSync(datei[s], "utf8"))}`).join("\n")}\n\\echo === Stand danach\n${pruef}\nrollback;\n`;
  const r = spawnSync("psql", ["-X", "-q", "-v", "ON_ERROR_STOP=1"], { input: sql, env, encoding: "utf8" });
  const aus = r.stdout ?? "", err = r.stderr ?? "", code = r.status;
  // stderr traegt die NOTICE-Zeilen und einen Abbruch.
  const meld = (err || "").split("\n").filter((z) => /NOTICE|ERROR|abgebrochen/.test(z)).map((z) => z.replace(/^psql:[^:]*:\d+: /, "")).join("\n    ");
  console.log(`${name} [${schritte.join(" -> ")}] exit ${code}\n    ${meld}\n${aus.split("=== Stand danach")[1]?.trim() ?? "(kein Stand: abgebrochen)"}\n`);
}
