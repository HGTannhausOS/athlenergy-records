// Mutanten der Migration 0160: Jede muss mit „0160 abgebrochen“ enden, die heile
// Fassung ohne. Lauf je Mutante: Rueckweg 0160 + (Vorzustand) + Mutante, eine
// Transaktion, zurueckgerollt (trocken.mjs). Schreibt nur in diesen Ordner.
//   node mutanten.mjs <worktree>
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";

const wt = process.argv[2];
const hier = new URL(".", import.meta.url).pathname;
const mig = readFileSync(`${wt}/supabase/migrations/0160_einwilligung_nur_ueber_link.sql`, "utf8");
const rueck = `${wt}/supabase/rueckweg/0160_rueckweg.sql`;
const ersetze = (alt, neu) => {
  if (!mig.includes(alt)) throw new Error(`Mutante greift nicht: ${alt}`);
  return mig.replace(alt, neu);
};
const GRANT = "grant select (id, player_id, scope, status, token_expires_at,";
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
];
let fehler = 0;
for (const [name, text, vorher, mussAbbrechen] of faelle) {
  const f = `${hier}mutante.sql`, v = `${hier}mutante-vorher.sql`;
  writeFileSync(f, text);
  writeFileSync(v, vorher + "\n");
  const r = spawnSync("node", [`${hier}trocken.mjs`, rueck, v, f], { encoding: "utf8" });
  const aus = r.stdout + r.stderr;
  const abbruch = /ERROR:\s+0160 abgebrochen: ([^\n]*)/.exec(aus);
  const ok = mussAbbrechen ? !!abbruch : !abbruch && r.status === 0;
  if (!ok) fehler++;
  console.log(`${ok ? "ok    " : "FALSCH"} ${name}: ${abbruch ? "bricht ab – " + abbruch[1].slice(0, 110) : `laeuft durch (exit ${r.status})`}`);
  if (!ok && !abbruch) console.log(aus.split("\n").filter((z) => /ERROR|exit/.test(z)).join("\n"));
}
console.log(fehler ? `${fehler} Faelle falsch` : `alle ${faelle.length} Faelle wie erwartet`);
process.exit(fehler ? 1 : 0);
