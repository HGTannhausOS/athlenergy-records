// Laeuft 0153 (oder eine Abwandlung) gegen den lokalen Stack, ath-pz7.14 Durchgang 2.
//   node lauf.mjs trocken                 Migration, am Ende rollback statt commit
//   node lauf.mjs vorab <datei.sql>       <datei.sql> und die Migration in EINER Transaktion, rollback
//   node lauf.mjs betreut-falsch          betreute_spieler ueber can_view_player statt can_coach_player, rollback
// Gibt stdout und stderr von psql aus und den Exitcode. Nichts davon wird committet:
// Jede Abwandlung prueft vorher, dass im Text kein commit mehr steht.
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";

const pfad = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz7.14-leseregeln-messwerte/supabase/migrations/0153_leserechte_messwerte.sql";
const text = readFileSync(pfad, "utf8");
const [art, datei] = process.argv.slice(2);
const ohneCommit = (s) => { const r = s.replace(/^commit;\s*$/m, "rollback;"); if (r === s) throw new Error("kein commit gefunden"); return r; };
let sql;
if (art === "trocken") sql = ohneCommit(text);
else if (art === "zeit") sql = "\\timing on\n" + ohneCommit(text); // Durchgang 3: Dauer je Anweisung
else if (art === "vorab-zeit") {
  const rumpf = ohneCommit(text).replace(/^begin;\s*$/m, "");
  sql = `\\timing on\nbegin;\n-- vorab: ${datei}\n${readFileSync(datei, "utf8")}\n${rumpf}`;
}
else if (art === "vorab") {
  const rumpf = ohneCommit(text).replace(/^begin;\s*$/m, "");
  sql = `begin;\n-- vorab: ${datei}\n${readFileSync(datei, "utf8")}\n${rumpf}`;
} else if (art === "betreut-falsch") {
  const r = text.replace("where public.can_coach_player(v.id)", "where public.can_view_player(v.id)");
  if (r === text) throw new Error("Stelle in betreute_spieler nicht gefunden");
  sql = ohneCommit(r);
} else if (art === "konten-null") {
  // Die Schleife der Selbstpruefung bekommt kein Konto: Sie muss abbrechen.
  const alt = "order by md5(id::text) limit 20)\n  loop";
  if (!text.includes(alt)) throw new Error("Schleife nicht gefunden");
  sql = ohneCommit(text.replace(alt, "order by md5(id::text) limit 20)\n    limit 0\n  loop"));
} else { console.error("Aufruf: trocken | vorab <datei.sql> | betreut-falsch"); process.exit(2); }
if (/^\s*commit\s*;/im.test(sql)) throw new Error("Abwandlung enthaelt noch ein commit");
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-v", "ON_ERROR_STOP=1"],
  { input: sql, encoding: "utf8" });
console.log(r.stdout);
console.log(r.stderr);
console.log(`EXIT ${r.status}`);
