// Durchgang 3 (F3): Mutanten der Selbstpruefung von 0160 gegen eine waehlbare
// Fassung der Migration. Jede Mutante muss mit „0160 abgebrochen“ enden, die
// heile Fassung ohne. Lauf je Fall: Rueckweg 0160 + (Vorzustand) + Migration,
// eine Transaktion, zurueckgerollt (trocken.mjs). Schreibt nur in diesen Ordner.
//   node mutanten-3.mjs <worktree> <migration.sql> <kennung>
// Neu gegenueber mutanten.mjs: V6 (SQL-Funktion mit Standard-Rumpf
// `begin atomic`, schreibt vbg_consents) und V7 (dasselbe, liest token).
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";

const [wt, migDatei, kennung] = process.argv.slice(2);
if (!wt || !migDatei || !kennung) throw new Error("Aufruf: node mutanten-3.mjs <worktree> <migration.sql> <kennung>");
const hier = new URL(".", import.meta.url).pathname;
const mig = readFileSync(migDatei, "utf8");
const rueck = `${wt}/supabase/rueckweg/0160_rueckweg.sql`;
const ersetze = (alt, neu) => {
  if (!mig.includes(alt)) throw new Error(`Mutante greift nicht: ${alt}`);
  return mig.replace(alt, neu);
};
const GRANT = "grant select (id, player_id, scope, status, token_expires_at,";
const V6 = [
  "create function public.zz_probe_atomic(p uuid) returns void language sql security definer set search_path = public",
  "begin atomic",
  "  update public.vbg_consents set status = 'granted', granted_at = now() where id = p;",
  "end;",
  "grant execute on function public.zz_probe_atomic(uuid) to authenticated;",
].join("\n");
const V7 = [
  "create function public.zz_probe_atomic_lies(p uuid) returns text language sql security definer set search_path = public",
  "begin atomic",
  "  select token from public.vbg_consents where id = p;",
  "end;",
  "grant execute on function public.zz_probe_atomic_lies(uuid) to authenticated;",
].join("\n");
const V8 = [
  "create function public.zz_probe_atomic_leere() returns void language sql security definer set search_path = public",
  "begin atomic",
  "  delete from public.vbg_export_log;",
  "end;",
  "grant execute on function public.zz_probe_atomic_leere() to authenticated;",
].join("\n");
const faelle = [
  ["heil", mig, "", false],
  ["M1 token in der Spaltenliste", ersetze(GRANT, "grant select (token, id, player_id, scope, status, token_expires_at,"), "", true],
  ["M2 tabellenweites SELECT statt Spalten", ersetze("grant select on public.vbg_export_log to authenticated;", "grant select on public.vbg_export_log to authenticated;\ngrant select on public.vbg_consents to authenticated;"), "", true],
  ["M3 Spalte fehlt in der Liste (revoked_by)", ersetze("purposes, revoked_by)\n  on public.vbg_consents", "purposes)\n  on public.vbg_consents"), "", true],
  ["M4 Schreibregel vbg_export_log_insert bleibt", ersetze("drop policy if exists vbg_export_log_insert on public.vbg_export_log;", ""), "", true],
  ["M5 TRUNCATE bleibt fuer authenticated", ersetze("revoke all on table public.vbg_export_log from public, anon, authenticated;", "revoke all on table public.vbg_export_log from public, anon, authenticated;\ngrant truncate on public.vbg_export_log to authenticated;"), "", true],
  ["M6 anon behaelt SELECT auf einer Spalte", ersetze("grant select on public.vbg_export_log to authenticated;", "grant select on public.vbg_export_log to authenticated;\ngrant select (status) on public.vbg_consents to anon;"), "", true],
  ["M7 service_role verliert DELETE", ersetze("grant select on public.vbg_export_log to authenticated;", "grant select on public.vbg_export_log to authenticated;\nrevoke delete on public.vbg_consents from service_role;"), "", true],
  ["M8 Leseregel geaendert", ersetze("grant select on public.vbg_export_log to authenticated;", "grant select on public.vbg_export_log to authenticated;\nalter policy vbg_consents_select on public.vbg_consents using (true);"), "", true],
  ["V1 unbekannte Regel vorher", mig, "create policy zz_probe on public.vbg_consents for select using (true);", true],
  ["V2 unbekannte Spalte vorher", mig, "alter table public.vbg_consents add column zz_probe text;", true],
  ["V3 Funktion nennt vbg_consents, authenticated darf sie", mig,
    "create function public.zz_probe() returns bigint language sql security definer set search_path = public as 'select count(*) from public.vbg_consents';\ngrant execute on function public.zz_probe() to authenticated;", true],
  ["V4 Sicht auf vbg_consents", mig, "create view public.zz_probe_v as select token from public.vbg_consents;", true],
  ["V5 Purge-Funktion fuer authenticated", mig, "grant execute on function public.vbg_purge_consent_proof() to authenticated;", true],
  ["V6 begin-atomic-Funktion schreibt vbg_consents, authenticated darf sie", mig, V6, true],
  ["V7 begin-atomic-Funktion liest token, authenticated darf sie", mig, V7, true],
  ["V8 begin-atomic-Funktion leert vbg_export_log (keine Spalte genannt)", mig, V8, true],
];
let fehler = 0;
for (const [name, text, vorher, mussAbbrechen] of faelle) {
  const f = `${hier}mutante-3-${kennung}.sql`, v = `${hier}mutante-3-${kennung}-vorher.sql`;
  writeFileSync(f, text);
  writeFileSync(v, vorher + "\n");
  const r = spawnSync("node", [`${hier}trocken.mjs`, rueck, v, f], { encoding: "utf8" });
  const aus = r.stdout + r.stderr;
  const abbruch = /ERROR:\s+0160 abgebrochen: ([^\n]*)/.exec(aus);
  const ok = mussAbbrechen ? !!abbruch : !abbruch && r.status === 0;
  if (!ok) fehler++;
  console.log(`${ok ? "ok    " : "FALSCH"} ${name}: ${abbruch ? "bricht ab – " + abbruch[1].slice(0, 160) : `laeuft durch (exit ${r.status})`}`);
  if (!abbruch) console.log("       " + aus.split("\n").filter((z) => /ERROR|Selbstpruefung ohne Abweichung/.test(z)).map((z) => z.slice(0, 160)).join("\n       "));
}
console.log(fehler ? `${kennung}: ${fehler} von ${faelle.length} Faellen falsch` : `${kennung}: alle ${faelle.length} Faelle wie erwartet`);
process.exit(fehler ? 1 : 0);
