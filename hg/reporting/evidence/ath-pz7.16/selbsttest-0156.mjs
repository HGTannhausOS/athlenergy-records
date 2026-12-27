// Selbsttest der Vor- und Selbstpruefung in 0156 (und im Rueckweg), lokal,
// jeder Fall in EINER Transaktion, die am Ende zurueckgerollt wird.
// Kaputte Fassung -> muss mit der genannten Meldung abbrechen; heile ->
// Schlussmeldung. Rot allein reicht nicht: geprueft wird die Meldung.
// Aufruf: node selbsttest-0156.mjs <worktree>
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const roh = (p) => readFileSync(join(root, p), "utf8");
// begin; und commit; der Datei raus: Die aeussere Transaktion rollt zurueck.
const ohneTx = (s) => s.split("\n").filter((z) => !/^\s*(begin|commit);\s*$/i.test(z)).join("\n");
const M = ohneTx(roh("supabase/migrations/0156_heute_berlin.sql"));
const R = ohneTx(roh("supabase/rueckweg/0156_rueckweg.sql"));

function psql(sql) {
  const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-A", "-t", "-q", "-v", "ON_ERROR_STOP=1"],
    { input: `begin;\n${sql}\nrollback;\n`, encoding: "utf8" });
  return { status: r.status, out: `${r.stdout}\n${r.stderr}` };
}
// Live-Rumpf einer Funktion veraendern (nur in der Transaktion).
const verbiege = (sig, von, nach) => `do $v$ declare d text := pg_get_functiondef('${sig}'::regprocedure); begin
  if position('${von}' in d) = 0 then raise exception 'Selbsttest: Stelle nicht gefunden'; end if;
  execute replace(d, '${von}', '${nach}'); end $v$;`;
const AB = "public.athlet_belastung(uuid,date,integer)";
const SPM = "public.set_player_meta(uuid,date,boolean,integer,boolean)";

const faelle = [
  ["0156 heil", M, "0156: heute in Berliner Zeit; Selbstpruefung ohne Abweichung."],
  ["0156 zweimal", `${M}\n${M}`, "athlet_belastung vorher schon Berliner Zeit"],
  // Im Fahrplan laeuft 0156 in Schritt 2, also VOR 0155: Dort koennen PUBLIC
  // und anon noch Ausfuehrrecht haben (set_player_meta hatte nie ein revoke).
  // 0156 darf das weder entziehen noch abbrechen; danach steht es noch da.
  ["0156 vor 0155 (PUBLIC/anon mit Recht)", `grant execute on function ${SPM} to public, anon;\n${M}\nselect 'acl-danach ' || proacl::text from pg_proc where oid = '${SPM}'::regprocedure;`, "0156: heute in Berliner Zeit; Selbstpruefung ohne Abweichung."],
  ["0156: Funktion fehlt", `drop function ${AB};\n${M}`, "0156 abgebrochen: Funktion athlet_belastung fehlt"],
  ["0156: Live-Rumpf fremd", `${verbiege(AB, "20), 1), 50)", "20), 1), 49)")}\n${M}`, "0156 abgebrochen: Der Rumpf von athlet_belastung weicht vom Repo"],
  ["0156: Datei-Rumpf weicht ab", M.replace("20), 1), 50)", "20), 1), 49)"), "0156 abgebrochen: Der neue Rumpf von athlet_belastung weicht"],
  ["0156: ein current_date bleibt", M.replace("if p_birthdate > (now() at time zone 'Europe/Berlin')::date then", "if p_birthdate > current_date then"), "0156 abgebrochen: set_player_meta liest noch current_date"],
  ["0156: Volatilitaet geaendert", M.replace("returns jsonb\nlanguage sql\nstable", "returns jsonb\nlanguage sql\nvolatile"), "0156 abgebrochen: Merkmale von athlet_belastung"],
  ["0156: Recht an anon dazu", M.replace("to authenticated;\n\n-- ---------- set_player_meta", "to authenticated, anon;\n\n-- ---------- set_player_meta"), "0156 abgebrochen: Merkmale von athlet_belastung"],
  ["0156: search_path geaendert", M.replace("security definer\nset search_path = public\nas $$\ndeclare", () => "security definer\nset search_path = public, pg_temp\nas $$\ndeclare"), "0156 abgebrochen: Merkmale von set_player_meta"],
  ["Rueckweg heil (nach 0156)", `${M}\n${R}`, "0156-Rueckweg: current_date wie nach 0146/0122; Selbstpruefung ohne Abweichung."],
  ["Rueckweg zweimal (auch ohne 0156)", `${R}\n${R}`, "athlet_belastung vorher schon current_date"],
  ["Rueckweg: Funktion fehlt", `${M}\ndrop function ${AB};\n${R}`, "0156-Rueckweg abgebrochen: Funktion athlet_belastung fehlt"],
  ["Rueckweg: Live-Rumpf fremd", `${M}\n${verbiege(SPM, "or age_years > 70", "or age_years > 71")}\n${R}`, "0156-Rueckweg abgebrochen: Der Rumpf von set_player_meta weicht"],
  ["Rueckweg: Datei-Rumpf weicht ab", `${M}\n${R.replace("or age_years > 70", "or age_years > 71")}`, "0156-Rueckweg abgebrochen: Der neue Rumpf von set_player_meta weicht"],
  ["Rueckweg: Berlin bleibt", `${M}\n${R.replace("where log_date <= current_date", "where log_date <= (now() at time zone 'Europe/Berlin')::date")}`, "0156-Rueckweg abgebrochen: athlet_belastung liest noch Berliner Zeit"],
];

let rot = 0;
for (const [name, sql, erwartet] of faelle) {
  const r = psql(sql);
  const ok = r.out.includes(erwartet);
  if (!ok) rot++;
  const zeile = r.out.split("\n").find((z) => /0156/.test(z) && /(abgebrochen|ohne Abweichung|vorher)/.test(z)) ?? "(keine 0156-Meldung)";
  // Die Meldung, an der der Fall entschieden wird: die erwartete, sonst die
  // erste ERROR-Zeile, sonst die letzte 0156-Zeile.
  const zeilen = r.out.split("\n");
  const zeige = zeilen.find((z) => z.includes(erwartet)) ?? zeilen.find((z) => /ERROR/.test(z)) ?? zeile;
  console.log(`${ok ? "ok  " : "ROT "} ${name} | exit ${r.status} | ${zeige.replace(/^.*?(ERROR|0156)/, "$1").slice(0, 170)}`);
}
console.log(rot === 0 ? `alle ${faelle.length} Faelle wie erwartet` : `${rot} von ${faelle.length} Faellen NICHT wie erwartet`);
process.exit(rot === 0 ? 0 : 1);
