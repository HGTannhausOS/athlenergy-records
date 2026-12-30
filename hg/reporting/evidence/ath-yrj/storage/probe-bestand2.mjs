// Durchgang 2: Bestandsprobe fuer den einmaligen Teil von 0172 (beide Richtungen).
// Alles in einer Transaktion, am Ende rollback. Erwartung: erwartung-bestand-2.md.
//   node probe-bestand2.mjs <worktree> [E1|E1b|E2|E3]
// Exitcode 0 = alle Proben wie erwartet, 1 = mindestens eine rot, 2 = Lauf gescheitert.
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { join } from "node:path";
const [wt, variante = ""] = process.argv.slice(2);
const hier = import.meta.dirname;
const zaehlRoh = readFileSync(join(hier, "zaehl-0172-v2.sql"), "utf8").trim().replace(/;$/, "");
let rumpf = readFileSync(join(wt, "supabase/migrations/0172_freigaben_enden_beim_deaktivieren.sql"), "utf8");
const ersetze = (alt, neu) => {
  const n = rumpf.split(alt).length - 1;
  if (n !== 1) { console.error(`Ersetzung nicht eindeutig (${n}x): ${alt.slice(0, 60)}`); process.exit(2); }
  rumpf = rumpf.replace(alt, neu);
};
ersetze("\nbegin;\n", "\n");
ersetze("\ncommit;\n", "\n");
const EINMAL = `with weg as (
  delete from public.cycle_access_grants g
  where exists (select 1 from public.profiles p
                where p.active = false and (p.id = g.player_id or p.id = g.staff_id))
  returning g.player_id, g.staff_id, g.category
)
insert into public.cycle_access_log (player_id, staff_id, category, action)
select player_id, staff_id, category, 'auto_revoke_deactivated' from weg;`;
const SELBST_AUS = ["raise exception E'0172 abgebrochen, nichts geaendert:%', meldung;", "null;"];
if (variante === "E1" || variante === "E1b") {
  ersetze("where p.active = false and (p.id = g.player_id or p.id = g.staff_id))", "where p.active = false and p.id = g.player_id)");
  if (variante === "E1b") ersetze(...SELBST_AUS);
} else if (variante === "E2") {
  ersetze(EINMAL, `with weg as (
  delete from public.cycle_access_grants g
  using public.profiles p
  where p.active = false and (p.id = g.player_id or p.id = g.staff_id)
  returning g.player_id, g.staff_id, g.category
)
insert into public.cycle_access_log (player_id, staff_id, category, action)
select player_id, staff_id, category, 'auto_revoke_deactivated' from weg;`);
} else if (variante === "E3") {
  ersetze(EINMAL, `insert into public.cycle_access_log (player_id, staff_id, category, action)
select g.player_id, g.staff_id, g.category, 'auto_revoke_deactivated' from public.cycle_access_grants g join public.profiles p on p.id = g.player_id where p.active = false
union all
select g.player_id, g.staff_id, g.category, 'auto_revoke_deactivated' from public.cycle_access_grants g join public.profiles p on p.id = g.staff_id where p.active = false;
delete from public.cycle_access_grants g
where exists (select 1 from public.profiles p where p.active = false and (p.id = g.player_id or p.id = g.staff_id));`);
} else if (variante) { console.error(`unbekannte Variante ${variante}`); process.exit(2); }

const V = (k) => `00000000-0000-0000-0000-0000000172${k}`;
const P = V("01"), Q = V("02"), R = V("03"), S = V("04"), S2 = V("05");
const konto = (id, rolle) => `insert into auth.users(id,instance_id,aud,role,email,raw_user_meta_data,raw_app_meta_data,created_at,updated_at) values ('${id}','00000000-0000-0000-0000-000000000000','authenticated','authenticated','probe-${id.slice(-4)}@example.invalid','{}','{}',now(),now());
update profiles set role='${rolle}', name='Probe ${id.slice(-4)}', team_id=(select id from teams order by id limit 1), club_id=(select club_id from teams order by id limit 1) where id='${id}';`;
const zaehl = (marke) => `select '${marke}|' || was || '|' || coalesce(werden_beendet::text, '') || '|' || coalesce(bleiben::text, '') from (${zaehlRoh}) z;`;
const probe = `'${P}','${Q}','${R}'`;
const log = (marke) => `select '${marke}|' || coalesce(string_agg(x, ',' order by x), '') from (select substr(player_id::text, 35) || '>' || substr(staff_id::text, 35) || ':' || category || 'x' || count(*) as x from cycle_access_log where action = 'auto_revoke_deactivated' and player_id in (${probe}) group by player_id, staff_id, category) z;
select '${marke}V|' || string_agg(substr(player_id::text, 35) || '=' || vbg_export_ok || '/' || (vbg_export_at is null), ',' order by player_id) from cycle_settings where player_id in (${probe});`;
const sql = `begin;
${zaehl("BASIS")}
${konto(P, "player")} ${konto(Q, "player")} ${konto(R, "player")} ${konto(S, "athletic_trainer")} ${konto(S2, "physio")}
insert into cycle_access_grants(player_id, staff_id, category) values
  ('${P}','${S}','detail'), ('${P}','${S2}','detail'), ('${Q}','${S}','detail'), ('${Q}','${S}','contraceptive'), ('${Q}','${S2}','detail'), ('${R}','${S2}','detail');
insert into cycle_settings(player_id, vbg_export_ok, vbg_export_at) values ('${P}', true, now()), ('${Q}', true, now()), ('${R}', true, now())
  on conflict (player_id) do update set vbg_export_ok = true, vbg_export_at = now();
set local session_replication_role = replica;
update profiles set active = false where id in ('${P}', '${S}');
set local session_replication_role = origin;
${zaehl("VOR")}
${rumpf}
${zaehl("NACH")}
${log("LOG")}
set constraints all immediate;
${rumpf}
${zaehl("ZWEIT")}
${log("LOG2")}
rollback;
`;
const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-v", "ON_ERROR_STOP=1", "-At"], { input: sql, encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
const zeilen = (r.stdout ?? "").split("\n");
const stderrZ = (r.stderr ?? "").split("\n");
const iFehler = stderrZ.findIndex((z) => /ERROR|FEHLER/.test(z));
const fehler = iFehler < 0 ? [] : stderrZ.slice(iFehler, iFehler + 4).filter((z) => z.trim());
const hinweise = (r.stderr ?? "").split("\n").filter((z) => /0172:/.test(z));
console.log(`Variante ${variante || "heil"}: psql Exitcode ${r.status}`);
for (const h of hinweise) console.log(`  Hinweis: ${h.replace(/^.*NOTICE:\s*/, "").slice(0, 120)}…`);
for (const f of fehler) console.log(`  Fehler: ${f}`);
const tab = (m) => Object.fromEntries(zeilen.filter((z) => z.startsWith(`${m}|`)).map((z) => { const [, was, a, b] = z.split("|"); return [was, [a === "" ? null : Number(a), b === "" ? null : Number(b)]]; }));
const B = tab("BASIS"), VOR = tab("VOR"), NACH = tab("NACH"), ZW = tab("ZWEIT");
if (!B.zyklus_freigaben) { console.log("  keine Basis-Zaehlung"); process.exit(2); }
let rot = 0, n = 0;
const pr = (name, ist, soll) => { n++; const ok = JSON.stringify(ist) === JSON.stringify(soll); if (!ok) rot++; console.log(`  ${ok ? "ok   " : "ROT  "} ${name}: ${JSON.stringify(ist)}${ok ? "" : ` statt ${JSON.stringify(soll)}`}`); };
const plus = (was, a, b) => [B[was][0] + a, B[was][1] === null ? null : B[was][1] + b];
pr("vorher zyklus_freigaben", VOR.zyklus_freigaben, plus("zyklus_freigaben", 4, 2));
pr("vorher davon_athletin_deaktiviert", VOR.davon_athletin_deaktiviert, plus("davon_athletin_deaktiviert", 2, 0));
pr("vorher davon_athletin_aktiv_betreuer_deaktiviert", VOR.davon_athletin_aktiv_betreuer_deaktiviert, plus("davon_athletin_aktiv_betreuer_deaktiviert", 2, 0));
pr("vorher aktive_athletinnen_die_freigaben_verlieren", VOR.aktive_athletinnen_die_freigaben_verlieren, plus("aktive_athletinnen_die_freigaben_verlieren", 1, 0));
pr("vorher deaktivierte_betreuer_mit_freigaben", VOR.deaktivierte_betreuer_mit_freigaben, plus("deaktivierte_betreuer_mit_freigaben", 1, 0));
pr("vorher deaktivierte_athletinnen_mit_freigabe", VOR.deaktivierte_athletinnen_mit_freigabe, plus("deaktivierte_athletinnen_mit_freigabe", 1, 0));
pr("vorher vbg_freigaben", VOR.vbg_freigaben, plus("vbg_freigaben", 1, 2));
pr("vorher protokoll", VOR.protokoll_auto_revoke_deactivated, B.protokoll_auto_revoke_deactivated);
if (!NACH.zyklus_freigaben) { console.log(`  kein Stand nach dem Rumpf (abgebrochen). ${n} Proben, ${rot} rot`); process.exit(fehler.length ? 1 : 2); }
pr("nachher zyklus_freigaben", NACH.zyklus_freigaben, [0, VOR.zyklus_freigaben[1]]);
for (const w of ["davon_athletin_deaktiviert", "davon_athletin_aktiv_betreuer_deaktiviert", "aktive_athletinnen_die_freigaben_verlieren", "deaktivierte_betreuer_mit_freigaben", "deaktivierte_athletinnen_mit_freigabe"])
  pr(`nachher ${w}`, NACH[w], [0, null]);
pr("nachher vbg_freigaben", NACH.vbg_freigaben, [0, VOR.vbg_freigaben[1]]);
pr("nachher protokoll", NACH.protokoll_auto_revoke_deactivated, [B.protokoll_auto_revoke_deactivated[0] + 4, null]);
const logZ = (m) => zeilen.find((z) => z.startsWith(`${m}|`))?.slice(m.length + 1);
// Kennung endet auf 01..05: P=01 Q=02 R=03 S=04 S2=05 (substr ab 35 = letzte zwei Zeichen)
pr("Protokoll der Probekonten: genau die vier, jede einmal", logZ("LOG"), "01>04:detailx1,01>05:detailx1,02>04:contraceptivex1,02>04:detailx1");
pr("VBG: P aus und Zeitpunkt leer, Q und R unveraendert", logZ("LOGV"), "01=false/true,02=true/false,03=true/false");
pr("zweiter Lauf: Zaehlung unveraendert", JSON.stringify(ZW), JSON.stringify(NACH));
pr("zweiter Lauf: Protokoll unveraendert", logZ("LOG2"), logZ("LOG"));
console.log(`  ${n} Proben, ${rot} rot`);
process.exit(rot ? 1 : 0);
