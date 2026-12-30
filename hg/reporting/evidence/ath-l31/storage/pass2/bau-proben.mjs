// Baut die Probedateien fuer storage ath-l31, Durchgang 2. Jede Datei laeuft
// in EINER Transaktion und endet mit rollback (ausser bewusst nicht: keine).
// Aufruf (aus dem Worktree): node <dieses Skript> <worktree> <zielordner>
import { readFileSync, writeFileSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { join } from "node:path";

const [wt, ziel] = process.argv.slice(2);
const MIG = "supabase/migrations/0170_freunde_sehen_gesperrte_nicht.sql";
const neu = readFileSync(join(wt, MIG), "utf8");
const alt = execFileSync("git", ["-C", wt, "show", `HEAD:${MIG}`], { encoding: "utf8" });
const rueck = readFileSync(join(wt, "supabase/rueckweg/0170_rueckweg.sql"), "utf8");
const fahrplan = readFileSync(join(wt, "docs/grosses-update.md"), "utf8");

/** Rumpf einer Datei ohne ihr eigenes begin;/commit; (genau je einmal). */
function ohneTransaktion(s, name) {
  const b = s.match(/^begin;$/gm)?.length ?? 0;
  const c = s.match(/^commit;$/gm)?.length ?? 0;
  if (b !== 1 || c !== 1) throw new Error(`${name}: begin ${b}-mal, commit ${c}-mal`);
  return s.replace(/^begin;$/m, "-- (begin der Datei entfernt)").replace(/^commit;$/m, "-- (commit der Datei entfernt)");
}
/** Abfrage aus dem Fahrplan unter <!-- abfrage: name --> */
function abfrage(name) {
  const i = fahrplan.indexOf(`<!-- abfrage: ${name} -->`);
  if (i < 0) throw new Error(`Abfrage ${name} fehlt`);
  const m = fahrplan.slice(i).match(/```sql\n([\s\S]*?)```/);
  return m[1].trim();
}

// Alle Mannschaften ohne Verein: teams.club_id ist laut 0007 NOT NULL, also
// nur nach `drop not null`, beides zurueckgerollt (Review Befund 3, Fall
// „echte Datenbank ohne Mannschaft mit Verein“).
const ohneVerein = `
alter table public.teams alter column club_id drop not null;
update public.teams set club_id = null;
select 'Setup: Mannschaften mit Verein ' || count(*) filter (where club_id is not null) || ' von ' || count(*) as setup from public.teams;
select 'Setup: Athleten mit Mannschaft ' || count(*) as setup from public.profiles where role::text = 'player' and team_id is not null;
`;
const kopf = "\\set ON_ERROR_STOP on\nbegin;\nset local lock_timeout = '5s';\n";
const fuss = "\nselect 'Ende: Selbstpruefung durchgelaufen' as ende;\nrollback;\n";

writeFileSync(join(ziel, "p1-alt-ohne-verein.sql"), kopf + ohneVerein + ohneTransaktion(alt, "alt") + fuss);
writeFileSync(join(ziel, "p2-neu-ohne-verein.sql"), kopf + ohneVerein + ohneTransaktion(neu, "neu") + fuss);
writeFileSync(join(ziel, "p3-neu-normal.sql"), kopf + ohneTransaktion(neu, "neu") + fuss);

// Gegenprobe der Selbstpruefung (wie Durchgang 1, an der neuen Fassung)
const von = neu.indexOf("create or replace function public.konto_gesperrt(");
const bis = neu.indexOf("comment on function public.konto_gesperrt", von);
const rumpf = neu.slice(von, bis);
const mutanten = {
  "m1-join": [["left join public.teams t", "join public.teams t"], ["left join public.clubs c", "join public.clubs c"]],
  "m2-profilverein": [["c.id = t.club_id", "c.id = p.club_id"]],
  "m3-ohne-active": [["select p.active is false\n        or public.zugang_abgelaufen", "select public.zugang_abgelaufen"]],
};
for (const [name, ersetzungen] of Object.entries(mutanten)) {
  let r = rumpf;
  for (const [a, b] of ersetzungen) {
    if (r.split(a).length !== 2) throw new Error(`${name}: „${a}“ nicht genau einmal im Rumpf`);
    r = r.replace(a, b);
  }
  const m = neu.slice(0, von) + r + neu.slice(bis);
  writeFileSync(join(ziel, `p4-${name}.sql`), kopf + ohneTransaktion(m, name) + fuss);
  writeFileSync(join(ziel, `p5-${name}-ohne-verein.sql`), kopf + ohneVerein + ohneTransaktion(m, name) + fuss);
}

// Befund 4: beide Abfragen in beiden Staenden
const qR = abfrage("0170-rueckweg");
const qC = abfrage("0170-c");
writeFileSync(join(ziel, "q1-mit-0170.sql"),
  `\\set ON_ERROR_STOP on\nselect 'Stand: mit 0170' as stand;\n${qR}\n${qC}\n`);
writeFileSync(join(ziel, "q2-nach-rueckweg.sql"),
  `${kopf}${ohneTransaktion(rueck, "rueckweg")}\nselect 'Stand: nach dem Rueckweg (zurueckgerollt)' as stand;\n${qR}\n` +
  `-- 0170-C nach dem Rueckweg: muss mit „function … does not exist“ abbrechen (Befund 4)\n\\set ON_ERROR_STOP off\n${qC}\nrollback;\n`);
console.log("geschrieben:", ["p1", "p2", "p3", "p4 x3", "p5 x3", "q1", "q2"].join(", "));
