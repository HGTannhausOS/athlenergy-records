// ath-yjo.3 storage: alte und neue Fassung von scripts/test-migrations.mjs
// gegen dieselben kaputten KOPIEN der Migrationen (nur in Scratch), dazu
// Mutanten der neuen Pruefung selbst. Nacheinander, je ein Lauf.
// Aufruf: node vergleich.mjs <worktree>
import { readFileSync, writeFileSync, copyFileSync, readdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const wt = process.argv[2];
const scratch = import.meta.dirname;
const kopie = join(scratch, "kopie");
const mig = join(kopie, "supabase/migrations");
copyFileSync(join(scratch, "test-migrations.alt.mjs"), join(kopie, "scripts/alt.mjs"));
copyFileSync(join(wt, "scripts/test-migrations.mjs"), join(kopie, "scripts/neu.mjs"));
const NEU = readFileSync(join(kopie, "scripts/neu.mjs"), "utf8");

const lauf = (skript) => {
  const r = spawnSync("node", [join(kopie, "scripts", skript)], { encoding: "utf8" });
  const fails = `${r.stdout}\n${r.stderr}`.split("\n").filter((z) => z.startsWith("FAIL") || z.startsWith("  "));
  return { code: r.status, fails, letzte: r.stdout.trim().split("\n").pop() };
};
const ersetze = (s, alt, neu) => {
  const t = s.replace(alt, neu);
  if (t === s) throw new Error(`Mutante ohne Wirkung: ${alt}`);
  return t;
};
const anhang = (zusatz) => (s) => `${s}\n${zusatz}\n`;
const datei = (nr) => {
  const f = readdirSync(mig).find((x) => x.startsWith(`${nr}_`));
  if (!f) throw new Error(`keine Datei ${nr}`);
  return f;
};

const mutanten = [
  // Plan Storage 8
  ["M1", "0157: grant-Zeile fuer block_week_cells entfernt", "0157", (s) => ersetze(s, "grant execute on function public.block_week_cells(uuid, date, date) to authenticated, service_role;", "")],
  ["M2", "0015: search_path aus coaches_team entfernt", "0015", (s) => ersetze(s, /(function public\.coaches_team\(t uuid\)\nreturns boolean language sql security definer) set search_path = public/, "$1")],
  ["M3", "0115: Pruefaufruf aus set_player_position entfernt (Pruefname steht hinter dem Rumpf im comment on)", "0115", (s) => ersetze(s, "if not public.can_coach_player(p_player) then", "if false then")],
  ["M3b", "0144: is_strict_admin aus exercise_in_use entfernt (steht hinter dem Rumpf noch einmal)", "0144", (s) => ersetze(s, "select (public.is_strict_admin() or public.is_athletic_trainer()", "select (public.is_athletic_trainer()")],
  // Die neun Fehlerformen an echten Dateien
  ["M4", "0145: Pruefaufruf in athlet_uebungen nur noch im Kommentar", "0145", (s) => ersetze(s, "select p_player as player_id where public.can_view_player(p_player)", "select p_player as player_id where true -- public.can_view_player(p_player)")],
  // Erster Entwurf von M5 nahm nur den search_path weg: block_week_cells ist in
  // 0127 security invoker und braucht keinen; die neue Fassung schwieg zu Recht.
  ["M5", "0127: create function block_week_cells als security definer, ohne search_path", "0127", (s) => ersetze(s, "security invoker\nset search_path = public\n", "security definer\n")],
  ["M6", "0161: neues can_x mit select true (mit grant)", "0161", anhang("create or replace function public.can_x(p uuid) returns boolean language sql security definer set search_path = public stable as $$ select true $$;\ngrant execute on function public.can_x(uuid) to authenticated;")],
  ["M7", "0006: search_path aus is_strict_admin entfernt", "0006", (s) => ersetze(s, "set search_path = public\n", "")],
  ["M8", "0153: drop athlet_gps_tag nach grant, neu angelegt ohne grant", "0153", anhang("drop function if exists public.athlet_gps_tag(uuid, date);\ncreate function public.athlet_gps_tag(p_player uuid, p_tag date) returns jsonb language sql stable security definer set search_path = public as $$ select null::jsonb where public.can_coach_player(p_player) $$;")],
  ["M8b", "0153: drop athlet_gps_tag nach grant, nicht neu angelegt", "0153", anhang("drop function public.athlet_gps_tag(uuid, date);")],
  ["M9", "0145: grant fuer athlet_uebungen nur noch im Kommentar", "0145", (s) => ersetze(s, "grant execute on function public.athlet_uebungen(uuid) to authenticated;", "-- grant execute on function public.athlet_uebungen(uuid) to authenticated;")],
  ["M10", "0153: exercise_in_use mit anderer Argumentliste, ohne grant", "0153", anhang("create or replace function public.exercise_in_use(p uuid, q int) returns boolean language sql stable security definer set search_path = public as $$ select public.is_strict_admin() $$;")],
  ["M11", "0153: revoke execute athlet_uebungen from authenticated nach dem grant", "0153", anhang("revoke execute on function public.athlet_uebungen(uuid) from authenticated;")],
  ["M12", "0153: security definer per alter function nachgereicht", "0153", anhang("alter function public.analytics_bucket_field(text) security definer;")],
  // Was die alte Fassung schon fand: muss die neue auch finden
  ["O1", "0145: Pruefaufruf aus athlet_uebung_saetze entfernt", "0145", (s) => ersetze(s, /(create or replace function public\.athlet_uebung_saetze\([\s\S]*?)where public\.can_view_player\(p_player\)/, "$1where true")],
  ["O2", "0145: search_path aus athlet_uebungen entfernt", "0145", (s) => ersetze(s, "set search_path = public", "")],
  ["O3", "0144: einziges grant fuer exercise_in_use entfernt", "0144", (s) => ersetze(s, "grant execute on function public.exercise_in_use(uuid) to authenticated, service_role;", "")],
  ["O4", "0142: revoke fuer handle_new_user entfernt", "0142", (s) => ersetze(s, "revoke execute on function public.handle_new_user() from public, anon, authenticated;", "")],
  ["O5", "0153: grant execute fuer handle_new_user zurueck", "0153", anhang("grant execute on function public.handle_new_user() to authenticated;")],
  // Bewusste Unterschiede (alt rot, neu gruen): offen zu benennen
  ["D1", "0153: grant fuer handle_new_user nur im Kommentar", "0153", anhang("-- grant execute on function public.handle_new_user() to authenticated;")],
  // Erster Entwurf von D2 (0138: can_view_player in der Selbstpruefung durch
  // true ersetzt) blieb in beiden gruen: 0138 nennt can_view_player hinter
  // lesbare_plaene noch an anderen Stellen. Deshalb ein eigener Fall am Dateiende.
  ["D2", "0153: definer-Funktion, die nur ueber betreute_spieler() prueft (Plan Storage 4)", "0153", anhang("create or replace function public.nur_ueber_menge() returns setof uuid language sql stable security definer set search_path = public as $$ select p.id from public.training_plans p where p.player_id in (select public.betreute_spieler()) $$;")],
];

const out = [];
const basisAlt = lauf("alt.mjs");
const basisNeu = lauf("neu.mjs");
out.push(`BASIS (unveraenderte Kopie): alt exit ${basisAlt.code} „${basisAlt.letzte}“ · neu exit ${basisNeu.code} „${basisNeu.letzte}“`);
for (const [id, was, nr, fn] of mutanten) {
  const f = datei(nr);
  const pfad = join(mig, f);
  const original = readFileSync(pfad, "utf8");
  writeFileSync(pfad, fn(original));
  try {
    const a = lauf("alt.mjs");
    const n = lauf("neu.mjs");
    out.push("", `${id} — ${was} (${f})`);
    out.push(`  alt: exit ${a.code} „${a.letzte}“`);
    for (const z of a.fails) out.push(`    ${z.trim()}`);
    out.push(`  neu: exit ${n.code} „${n.letzte}“`);
    for (const z of n.fails) out.push(`    ${z.trim()}`);
  } finally {
    writeFileSync(pfad, original);
  }
}

// Mutanten der neuen Pruefung selbst: Welcher Selbsttest wird rot?
const T = [
  ["T1", "Rumpf reicht bis zum Dateiende (alte Blockgrenze)", "rumpf: code.slice(rumpfStart, rumpfEnde),", "rumpf: code.slice(rumpfStart),"],
  ["T2", "Kommentare bleiben stehen", "  const code = nurCodeOhneQuotes(s);\n  const funktionen = [];", "  const code = s.replace(/\"/g, \"\");\n  const funktionen = [];"],
  ["T3", "nur create or replace", "const re = /\\bcreate\\s+(?:or\\s+replace\\s+)?function", "const re = /\\bcreate\\s+or\\s+replace\\s+function"],
  ["T4", "Namensmuster can_/is_/coaches_ wieder uebersprungen", "  for (const { f, name, kopf, rumpf, klauseln } of funktionen) {\n", "  for (const { f, name, kopf, rumpf, klauseln } of funktionen) {\n    if (/^(can_|is_|coaches_)/.test(name)) continue;\n"],
  ["T5", "Hilfsfunktionen auch vom search_path befreit", "if (definer && !/\\bset\\s+search_path", "if (definer && !HILFSFUNKTIONEN.has(name) && !/\\bset\\s+search_path"],
  ["T6", "Schluessel nur der Name", "const k = `${e.name}(${e.typen})`;", "const k = e.name;"],
  ["T7", "drop nimmt kein Recht", "if (e.art === \"drop\") Object.assign(st, { da: false, auth: false, pub: false, verlust: wo });", "if (e.art === \"drop\") {}"],
  ["T8", "revoke wird nicht gelesen", "/\\brevoke (grant option for )?", "/\\brevokeX (grant option for )?"],
  ["T9", "abgeleitete Pruefnamen ungeprueft", "if (PRUEF_ABGELEITET.has(name) && !grundname.test(ohneNamen))", "if (false)"],
  ["T10", "Klauseln aus dem Rest der Datei", "klauseln: `${kopf} ${code.slice(rumpfEnde + marke.length, ende)}`,", "klauseln: `${kopf} ${code.slice(rumpfEnde + marke.length)}`,"],
  ["T11", "grant zaehlt fuer jede Rolle (wie alt)", "if (e.rollen.includes(\"authenticated\")) st.auth = true;", "st.auth = true;"],
  ["T12", "alter function nicht gelesen", "if ((t = x.match(/\\balter (?:function|routine) \\S+/i))) {", "if (false) {"],
];
out.push("", "MUTANTEN DER NEUEN PRUEFUNG (echte Migrationen unveraendert):");
for (const [id, was, alt, neu] of T) {
  const t = NEU.replace(alt, neu);
  if (t === NEU) { out.push(`${id} — ${was}: ERSETZUNG OHNE WIRKUNG`); continue; }
  writeFileSync(join(kopie, "scripts/t.mjs"), t);
  const r = lauf("t.mjs");
  out.push(`${id} — ${was}: exit ${r.code} „${r.letzte}“`);
  for (const z of r.fails.filter((x) => x.startsWith("FAIL"))) out.push(`    ${z}`);
}
writeFileSync(join(scratch, "vergleich-ausgabe.txt"), `${out.join("\n")}\n`);
console.log(out.join("\n"));
