// Baut die Ketten K2-K6 (Reihenfolgen nach 0166) mit kette.mjs; jede in
// einer Transaktion mit rollback. Laeuft nichts gegen die Datenbank.
import { spawnSync } from "node:child_process";
const R = "/Users/lukaslue/orca/workspaces/athlenergy/ath-a3f";
const D = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-a3f/storage";
const M = (n) => `${R}/supabase/migrations/${n}`;
const W = (n) => `${R}/supabase/rueckweg/${n}_rueckweg.sql`;
const m0166 = M("0166_akte_nur_was_die_app_anbietet.sql");
const m0164 = M("0164_akte_nur_behandelnde.sql");
const m0165 = M("0165_eintragen_wie_app.sql");
const m0154 = M("0154_leserechte_trainingstabellen.sql");
const m0155 = M("0155_anon_ohne_rechte.sql");
const K = {
  // 0164 und ein erneuter Teil von 0078 (die Funktion)
  k2: ["@kat:N0", "@s1:N0", `@abbruch:${m0164}`,
    `${D}/teil-0078-funktion.sql`, "@s1:F", `@abbruch:${m0166}`, `@abbruch:${m0164}`,
    W("0166"), m0164, m0166, "@kat:N1", "@s1:N1",
    W("0164"), "@s1:R164", `@abbruch:${m0166}`, `@abbruch:${m0164}`, W("0166"), m0164, m0166, "@kat:N2",
    W("0166"), W("0164"), "@s1:RR", m0164, m0166, "@kat:N3"],
  // 0154 erneut und Rueckweg 0154
  k3: ["@kat:N0", `@abbruch:${m0154}`, `@abbruch:${W("0154")}`,
    W("0166"), W("0154"), m0154, m0166, "@kat:N1",
    W("0166"), m0154, m0166, "@kat:N2",
    W("0154"), `@abbruch:${m0154}`, W("0166"), m0154, m0166, "@kat:N3"],
  // erneuter Teil von 0078/0080 (Regeln for all)
  k4: ["@kat:N0", "@s1:N0", `${D}/teil-0078-0080.sql`, "@s1:T", `@abbruch:${W("0166")}`,
    m0166, "@kat:N1", "@s1:N1"],
  // 0165 erneut, Rueckweg 0165 und 0165 nach 0166
  k5: ["@kat:N0", m0165, "@kat:N1", W("0165"), "@s1:R165", m0165, "@kat:N2", "@s1:N2"],
  // Rueckweg 0155 nach 0166, und die richtige Reihenfolge
  k6: ["@kat:N0", W("0155"), "@s1:R155", "@kat:R155", `@abbruch:${W("0166")}`, `@abbruch:${m0166}`,
    m0155, "@kat:N1",
    W("0166"), W("0155"), "@kat:RR", m0155, m0166, "@kat:N2"],
  // fremder search_path vor jeder Datei (wie nach 0155 in derselben Sitzung)
  k7: ["@kat:N0", "@sql:set local search_path = pg_catalog, pg_temp;", W("0166"), "@kat:R1",
    "@sql:set local search_path = pg_catalog, pg_temp;", W("0166"), "@kat:R2",
    "@sql:set local search_path = pg_catalog, pg_temp;", m0166, "@kat:N1",
    "@sql:set local search_path = pg_catalog, pg_temp;", m0166, "@kat:N2"],
};
for (const [name, schritte] of Object.entries(K)) {
  const r = spawnSync("node", [`${D}/kette.mjs`, R, `${D}/${name}.sql`, ...schritte], { encoding: "utf8" });
  process.stdout.write(r.stdout + r.stderr);
  if (r.status !== 0) process.exit(1);
}
