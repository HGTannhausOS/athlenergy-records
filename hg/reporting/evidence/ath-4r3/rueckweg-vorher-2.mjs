// rueckweg-vorher (Durchgang 2), woertlich aus dem Fahrplan. Erst am Stand,
// dann in einer zurueckgerollten Transaktion mit synthetischen Zeilen, damit
// jede neue Spalte einmal ungleich 0 zaehlt: zwei GPS-Zeilen einer zweiten
// Einheit an EINEM Tag (zwei Kennzahlen), eine an einem zweiten Tag, eine
// Mannschaft mit GPS-Einstellung, ein Upload mit Einheit ohne System.
// Danach: Laeuft sie nach dem Rueckweg 0152 noch? (Erwartet: nein, Abbruch.)
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { psql, abfrageAusFahrplan, WT } from "./probe.mjs";

const q = abfrageAusFahrplan("rueckweg-vorher");
const rw0152 = readFileSync(join(WT, "supabase/rueckweg/0152_rueckweg.sql"), "utf8")
  .split("\n").filter((z) => !/^(begin|commit);\s*$/.test(z)).join("\n");
const arg = { einzeln: true, args: ["-A", "-F", " | "] };

let r = psql(`begin;\n${q}\nrollback;\n`, arg);
console.log("--- am Stand (Demodaten)\n" + r.out.trim() + `\nexit ${r.status}`);

r = psql(`begin;
create temp table e as select player_id, entry_date, parameter_key from public.load_entries order by player_id, entry_date, parameter_key limit 1;
insert into public.load_entries (player_id, entry_date, parameter_key, value, session_no)
  select l.player_id, l.entry_date, l.parameter_key, l.value, 2 from public.load_entries l
  where l.player_id = (select player_id from e) and l.entry_date = (select entry_date from e)
  order by l.parameter_key limit 2;
insert into public.load_entries (player_id, entry_date, parameter_key, value, session_no)
  select l.player_id, l.entry_date, l.parameter_key, l.value, 2 from public.load_entries l
  where l.entry_date <> (select entry_date from e) and l.session_no = 1
  order by l.entry_date, l.player_id, l.parameter_key limit 1;
update public.monitoring_config set gps_min_minuten = 45 where team_id = (select min(team_id::text)::uuid from public.monitoring_config);
insert into public.tracker_uploads (team_id, filename) select min(team_id::text)::uuid, 'ohne-system.csv' from public.monitoring_config;
insert into public.tracker_uploads (team_id, filename, session_no) select min(team_id::text)::uuid, 'einheit-2.csv', 2 from public.monitoring_config;
select 'Soll: mannschaften_gps_einstellungen 1, gps_zeilen_zweite_einheit 3, gps_tage_zweite_einheit 2, uploads_mit_system_oder_einheit 1 (von 2 Uploads)' as hinweis;
select count(*) as uploads_gesamt from public.tracker_uploads;
${q}
rollback;
`, arg);
console.log("--- mit synthetischen Zeilen (zurueckgerollt)\n" + r.out.trim() + "\n" + r.err.split("\n").filter((z) => /ERROR/.test(z)).join("\n") + `\nexit ${r.status}`);

r = psql(`begin;\n${rw0152}\n${q}\nrollback;\n`, arg);
console.log("--- nach Rueckweg 0152 (zurueckgerollt), erwartet Abbruch\n" + r.out.trim() + "\n" + r.err.split("\n").filter((z) => /ERROR/.test(z)).join("\n") + `\nexit ${r.status}`);

// Nach den Rueckwegen 0133 und 0136 (2.7, Schritte 1 und 2) laeuft sie noch.
const ohneRahmen = (nr) => readFileSync(join(WT, `supabase/rueckweg/${nr}_rueckweg.sql`), "utf8")
  .split("\n").filter((z) => !/^(begin|commit);\s*$/.test(z)).join("\n");
r = psql(`begin;\n${ohneRahmen("0133")}\n${ohneRahmen("0136")}\n${q}\nrollback;\n`, arg);
console.log("--- nach Rueckweg 0133 und 0136 (zurueckgerollt), erwartet: laeuft\n" + r.out.trim() + "\n" + r.err.split("\n").filter((z) => /ERROR/.test(z)).join("\n") + `\nexit ${r.status}`);
