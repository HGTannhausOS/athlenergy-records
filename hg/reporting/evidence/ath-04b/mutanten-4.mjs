// Durchgang 4 (N4): Huelle um vbg_purge_consent_proof. Jede Mutante muss mit
// „0160 abgebrochen“ enden, die heile Fassung ohne. Lauf je Fall wie
// mutanten-3.mjs: Rueckweg 0160 + (Vorzustand) + Migration, EINE Transaktion,
// zurueckgerollt (trocken.mjs). Schreibt nur in diesen Ordner.
//   node mutanten-4.mjs <worktree> <migration.sql> <kennung>
// V3 und V6 aus Durchgang 3 laufen mit, damit sichtbar bleibt, dass die
// erweiterte Suche die alten Faelle weiter findet.
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";

const [wt, migDatei, kennung] = process.argv.slice(2);
if (!wt || !migDatei || !kennung) throw new Error("Aufruf: node mutanten-4.mjs <worktree> <migration.sql> <kennung>");
const hier = new URL(".", import.meta.url).pathname;
const mig = readFileSync(migDatei, "utf8");
const rueck = `${wt}/supabase/rueckweg/0160_rueckweg.sql`;
const V3 = "create function public.zz_probe() returns bigint language sql security definer set search_path = public as 'select count(*) from public.vbg_consents';\ngrant execute on function public.zz_probe() to authenticated;";
const V6 = [
  "create function public.zz_probe_atomic(p uuid) returns void language sql security definer set search_path = public",
  "begin atomic",
  "  update public.vbg_consents set status = 'granted', granted_at = now() where id = p;",
  "end;",
  "grant execute on function public.zz_probe_atomic(uuid) to authenticated;",
].join("\n");
// V9: Huelle mit Rumpf als Zeichenkette (plpgsql), nennt nur die Loeschfunktion.
const V9 = [
  "create function public.zz_huelle() returns integer language plpgsql security definer set search_path = public as $h$",
  "begin",
  "  perform public.vbg_purge_consent_proof();",
  "  return 0;",
  "end $h$;",
  "grant execute on function public.zz_huelle() to authenticated;",
].join("\n");
// V10: dieselbe Huelle als SQL-Rumpf in Standardform: prosrc ist leer, nur
// pg_depend (auf pg_proc) kennt den Aufruf.
const V10 = [
  "create function public.zz_huelle_atomic() returns integer language sql security definer set search_path = public",
  "begin atomic",
  "  select public.vbg_purge_consent_proof();",
  "end;",
  "grant execute on function public.zz_huelle_atomic() to authenticated;",
].join("\n");
const faelle = [
  ["heil", "", false],
  ["V3 Funktion nennt vbg_consents, authenticated darf sie", V3, true],
  ["V6 begin-atomic-Funktion schreibt vbg_consents, authenticated darf sie", V6, true],
  ["V9 plpgsql-Huelle ruft vbg_purge_consent_proof, authenticated darf sie", V9, true],
  ["V10 begin-atomic-Huelle ruft vbg_purge_consent_proof, authenticated darf sie", V10, true],
];
let fehler = 0;
for (const [name, vorher, mussAbbrechen] of faelle) {
  const v = `${hier}mutante-4-${kennung}-vorher.sql`;
  writeFileSync(v, vorher + "\n");
  const r = spawnSync("node", [`${hier}trocken.mjs`, rueck, v, migDatei], { encoding: "utf8" });
  const aus = r.stdout + r.stderr;
  const abbruch = /ERROR:\s+0160 abgebrochen: ([^\n]*)/.exec(aus);
  const ok = mussAbbrechen ? !!abbruch : !abbruch && r.status === 0;
  if (!ok) fehler++;
  console.log(`${ok ? "ok    " : "FALSCH"} ${name}: ${abbruch ? "bricht ab – " + abbruch[1].slice(0, 200) : `laeuft durch (exit ${r.status})`}`);
  if (!abbruch) console.log("       " + aus.split("\n").filter((z) => /ERROR|Selbstpruefung ohne Abweichung/.test(z)).map((z) => z.slice(0, 160)).join("\n       "));
}
console.log(fehler ? `${kennung}: ${fehler} von ${faelle.length} Faellen falsch` : `${kennung}: alle ${faelle.length} Faelle wie erwartet`);
process.exit(fehler ? 1 : 0);
