// critical ath-yjo.3 Runde 1: eigene Mutanten, nur an der Kopie in Scratch.
// Teil R: kaputte Migrationen, alte und neue Fassung nacheinander.
// Teil S: Mutanten der neuen Pruefung selbst gegen ihren Selbsttest und die
// echten Migrationen. Je Variante ein Lauf, nacheinander.
import { readFileSync, writeFileSync, readdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const k = join(import.meta.dirname, "kopie");
const mig = join(k, "supabase/migrations");
const NEU = readFileSync(join(k, "scripts/neu.mjs"), "utf8");
const lauf = (skript) => {
  const r = spawnSync("node", [join(k, "scripts", skript)], { encoding: "utf8" });
  const zeilen = `${r.stdout}\n${r.stderr}`.split("\n");
  const fails = [];
  for (let i = 0; i < zeilen.length; i++) {
    if (!zeilen[i].startsWith("FAIL")) continue;
    let z = zeilen[i];
    for (let j = i + 1; j < zeilen.length && zeilen[j].startsWith("  "); j++) z += ` ⏎ ${zeilen[j].trim()}`;
    fails.push(z.slice(0, 400));
  }
  return { code: r.status, fails, letzte: r.stdout.trim().split("\n").pop() };
};
const datei = (nr) => readdirSync(mig).find((x) => x.startsWith(`${nr}_`));
const ersetze = (alt, neu) => (s) => {
  const t = s.replace(alt, neu);
  if (t === s) throw new Error(`ohne Wirkung: ${alt}`);
  return t;
};
const anhang = (z) => (s) => `${s}\n${z}\n`;

const R = [
  ["R1", "0142: anon aus dem revoke von handle_new_user (anon nur noch ueber 0155 global)", "0142", ersetze("from public, anon, authenticated;", "from public, authenticated;")],
  ["R2", "0133: anon aus dem revoke von cycle_freigaben_aufraeumen", "0133", ersetze("from public, anon, authenticated;", "from public, authenticated;")],
  ["R3", "0138: lesbare_spieler fragt can_view_player nicht mehr", "0138", ersetze("where public.can_view_player(v.id)", "where true")],
  ["R4", "0161: neue create function (ohne or replace), definer, ohne Pruefung, mit grant", "0161", anhang("create function public.neu_x(p uuid) returns int language sql stable security definer set search_path = public as $$ select count(*)::int from public.profiles $$;\ngrant execute on function public.neu_x(uuid) to authenticated;")],
  ["R5", "0161: procedure, definer, ohne Pruefung, ohne search_path", "0161", anhang("create procedure public.neu_p(p uuid) language plpgsql security definer as $$ begin delete from public.profiles where id = p; end $$;\ngrant execute on procedure public.neu_p(uuid) to authenticated;")],
  ["R6", "0161: drop … cascade + neu angelegt fuer die App-Funktion exercise_in_use, ohne grant", "0161", anhang("drop function if exists public.exercise_in_use(uuid) cascade;\ncreate function public.exercise_in_use(e uuid) returns boolean language sql stable security definer set search_path = public as $$ select public.is_strict_admin() $$;")],
  ["R7", "0161: revoke execute fuer alle Funktionen von authenticated", "0161", anhang("revoke execute on all functions in schema public from authenticated;")],
  ["R8", "0161: grant fuer neue App-Funktion nur im Rumpf einer nie gerufenen Funktion", "0161", anhang("drop function public.exercise_in_use(uuid);\ncreate function public.exercise_in_use(e uuid) returns boolean language sql stable security definer set search_path = public as $$ select public.is_strict_admin() $$;\ncreate function public.wartung_y() returns void language plpgsql security definer set search_path = public as $$ begin if public.is_strict_admin() then grant execute on function public.exercise_in_use(uuid) to authenticated; end if; end $$;\ngrant execute on function public.wartung_y() to service_role;")],
  ["R9", "0161: Pruefname nur per perform, Ergebnis verworfen", "0161", anhang("create function public.neu_z(p uuid) returns bigint language plpgsql stable security definer set search_path = public as $$ begin perform public.can_view_player(p); return (select count(*) from public.profiles); end $$;\ngrant execute on function public.neu_z(uuid) to authenticated;")],
  ["R10", "0161: Leerraum nach public. in der Anlage", "0161", anhang("create function public. neu_w(p uuid) returns bigint language sql stable security definer as $$ select count(*) from public.profiles $$;\ngrant execute on function public.neu_w(uuid) to authenticated;")],
  ["R11", "0144: grant exercise_in_use als grant all (alt: rot erwartet, richtig: still)", "0144", ersetze("grant execute on function public.exercise_in_use(uuid) to", "grant all on function public.exercise_in_use(uuid) to")],
  ["R12", "0144: grant exercise_in_use ohne Schema (alt: rot erwartet, richtig: still)", "0144", ersetze("grant execute on function public.exercise_in_use(uuid) to", "grant execute on function exercise_in_use(uuid) to")],
];

const S = [
  ["S1", "drop … cascade wird nicht mehr verstanden", "(?: (?:cascade|restrict))?$/i))) {\n      anweisungen.push({ f, pos, art: \"drop\"", "$/i))) {\n      anweisungen.push({ f, pos, art: \"drop\""],
  ["S2", "grant auf anderes Schema zaehlt (leseZiele)", "if (!r || (r[1] && r[1].toLowerCase() !== \"public\")) return null;", "if (!r) return null;"],
  ["S3", "grant on all functions in JEDEM Schema zaehlt", "return alle[1].split(\",\").some((x) => x.trim().toLowerCase() === \"public\") ? [{ alle: true }] : [];", "return [{ alle: true }];"],
  ["S4", "eigener Name zaehlt wieder als Pruefung", "const ohneNamen = rumpf.replace(new RegExp(`\\\\b${name}\\\\b`, \"gi\"), \"\");", "const ohneNamen = rumpf;"],
  ["S5", "Pruefnamen ohne Wortgrenze (Teilzeichenkette, wie alt)", "const wort = (namen) => new RegExp(`\\\\b(?:${namen.join(\"|\")})\\\\b`, \"i\");", "const wort = (namen) => new RegExp(`(?:${namen.join(\"|\")})`, \"i\");"],
  ["S6", "Trigger: globaler Entzug zaehlt nicht (nur Einzelnennung)", "      .filter((a) => a.art === \"revoke\" && a.ziele.some((z) => trifft(z, name)))", "      .filter((a) => a.art === \"revoke\" && a.ziele.some((z) => z.name === name))"],
  ["S7", "nicht schliessendes Marken-Zitat: Rumpf bis Dateiende", "    if (rumpfEnde < 0) {\n      fehler.push(`${f}: Funktion ${name}: Dollar-Zitat ${marke} schliesst nicht`);\n      break;\n    }", "    if (false) {}"],
  ["S8", "with grant option bleibt in der Rolle", ".replace(/\\bwith grant option\\b/gi, \"\")", ""],
  ["S9", "PRUEF_ABGELEITET-Pruefung verlangt nur irgendeinen Pruefnamen", "if (PRUEF_ABGELEITET.has(name) && !grundname.test(ohneNamen))", "if (PRUEF_ABGELEITET.has(name) && !pruefname.test(ohneNamen))"],
  ["S10", "Lesefehler (Rumpf ohne Dollar-Zitat) still uebersprungen", "      fehler.push(`${f}: Funktion ${name}: Rumpf ohne Dollar-Zitat, die Pruefung kann ihn nicht lesen`);\n", ""],
  ["S11", "revoke from public nimmt auch das Recht von authenticated (Wortlaut des Plans)", "if (e.rollen.includes(\"public\") && st.pub) Object.assign(st, { pub: false, verlust: wo });", "if (e.rollen.includes(\"public\")) Object.assign(st, { pub: false, auth: false, verlust: wo });"],
];

const out = [];
const bA = lauf("alt.mjs"), bN = lauf("neu.mjs");
out.push(`BASIS: alt exit ${bA.code} „${bA.letzte}“ · neu exit ${bN.code} „${bN.letzte}“`);
for (const [id, was, nr, fn] of R) {
  const pfad = join(mig, datei(nr));
  const orig = readFileSync(pfad, "utf8");
  writeFileSync(pfad, fn(orig));
  try {
    const a = lauf("alt.mjs"), n = lauf("neu.mjs");
    out.push("", `${id} — ${was} (${datei(nr)})`, `  alt: exit ${a.code} „${a.letzte}“`);
    for (const z of a.fails) out.push(`    ${z}`);
    out.push(`  neu: exit ${n.code} „${n.letzte}“`);
    for (const z of n.fails) out.push(`    ${z}`);
  } finally {
    writeFileSync(pfad, orig);
  }
}
out.push("", "MUTANTEN DER NEUEN PRUEFUNG (Migrationen unveraendert):");
for (const [id, was, alt, neu] of S) {
  const t = NEU.replace(alt, neu);
  if (t === NEU) { out.push(`${id} — ${was}: ERSETZUNG OHNE WIRKUNG`); continue; }
  writeFileSync(join(k, "scripts/s.mjs"), t);
  const r = lauf("s.mjs");
  out.push(`${id} — ${was}: exit ${r.code} „${r.letzte}“`);
  for (const z of r.fails) out.push(`    ${z}`);
}
// Kopie wieder auf den Stand der Basis pruefen
const e = lauf("neu.mjs");
out.push("", `NACHHER: neu exit ${e.code} „${e.letzte}“`);
writeFileSync(join(import.meta.dirname, "mutanten-ausgabe.txt"), `${out.join("\n")}\n`);
console.log(out.join("\n"));
