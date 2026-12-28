// ath-yjo.3 storage 2: drei Fassungen von scripts/test-migrations.mjs gegen
// dieselben kaputten KOPIEN der Migrationen (nur in Scratch): vor der Aufgabe
// (test-migrations.alt.mjs), erster Durchgang 4deeba8 (test-migrations.v1.mjs),
// dieser Durchgang (Worktree). Dazu Mutanten der neuen Pruefung selbst:
// Welcher Fall wird rot? Nacheinander, je ein Lauf. Danach jede Datei zurueck.
// Aufruf: node vergleich-2.mjs <worktree>
import { readFileSync, writeFileSync, copyFileSync, readdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const wt = process.argv[2];
const scratch = import.meta.dirname;
const kopie = join(scratch, "kopie");
const mig = join(kopie, "supabase/migrations");
copyFileSync(join(scratch, "test-migrations.alt.mjs"), join(kopie, "scripts/vor.mjs"));
copyFileSync(join(scratch, "test-migrations.v1.mjs"), join(kopie, "scripts/v1.mjs"));
copyFileSync(join(wt, "scripts/test-migrations.mjs"), join(kopie, "scripts/v2.mjs"));
const V2 = readFileSync(join(kopie, "scripts/v2.mjs"), "utf8");

const lauf = (skript) => {
  const r = spawnSync("node", [join(kopie, "scripts", skript)], { encoding: "utf8", timeout: 120000 });
  const zeilen = `${r.stdout}\n${r.stderr}`.split("\n");
  const fails = [];
  for (let i = 0; i < zeilen.length; i++) {
    if (!zeilen[i].startsWith("FAIL")) continue;
    let z = zeilen[i];
    for (let j = i + 1; j < zeilen.length && zeilen[j].startsWith("  "); j++) z += ` ⏎ ${zeilen[j].trim()}`;
    fails.push(z.slice(0, 600));
  }
  return { code: r.status, fails, letzte: r.stdout.trim().split("\n").pop() };
};
const ersetze = (alt, neu) => (s) => {
  const t = s.replace(alt, () => neu);
  if (t === s) throw new Error(`Mutante ohne Wirkung: ${alt}`);
  return t;
};
const anhang = (zusatz) => (s) => `${s}\n${zusatz}\n`;
const datei = (nr) => {
  const f = readdirSync(mig).find((x) => x.startsWith(`${nr}_`));
  if (!f) throw new Error(`keine Datei ${nr}`);
  return f;
};

const DEF_EIU = "returns boolean language sql stable security definer set search_path = public as $$ select public.is_strict_admin() $$;";
const mutanten = [
  // storage 1 (vergleich.mjs), unveraendert
  ["M1", "0157: grant-Zeile fuer block_week_cells entfernt", "0157", ersetze("grant execute on function public.block_week_cells(uuid, date, date) to authenticated, service_role;", "")],
  ["M2", "0015: search_path aus coaches_team entfernt", "0015", (s) => { const t = s.replace(/(function public\.coaches_team\(t uuid\)\nreturns boolean language sql security definer) set search_path = public/, "$1"); if (t === s) throw new Error("M2"); return t; }],
  ["M3", "0115: Pruefaufruf aus set_player_position entfernt", "0115", ersetze("if not public.can_coach_player(p_player) then", "if false then")],
  ["M3b", "0144: is_strict_admin aus exercise_in_use entfernt", "0144", ersetze("select (public.is_strict_admin() or public.is_athletic_trainer()", "select (public.is_athletic_trainer()")],
  ["M4", "0145: Pruefaufruf athlet_uebungen nur im Kommentar", "0145", ersetze("select p_player as player_id where public.can_view_player(p_player)", "select p_player as player_id where true -- public.can_view_player(p_player)")],
  ["M5", "0127: block_week_cells security definer ohne search_path", "0127", ersetze("security invoker\nset search_path = public\n", "security definer\n")],
  ["M6", "0161: neues can_x mit select true", "0161", anhang("create or replace function public.can_x(p uuid) returns boolean language sql security definer set search_path = public stable as $$ select true $$;\ngrant execute on function public.can_x(uuid) to authenticated;")],
  ["M7", "0006: search_path aus is_strict_admin", "0006", ersetze("set search_path = public\n", "")],
  ["M8", "0153: drop athlet_gps_tag nach grant, neu ohne grant", "0153", anhang("drop function if exists public.athlet_gps_tag(uuid, date);\ncreate function public.athlet_gps_tag(p_player uuid, p_tag date) returns jsonb language sql stable security definer set search_path = public as $$ select null::jsonb where public.can_coach_player(p_player) $$;")],
  ["M8b", "0153: drop athlet_gps_tag, nicht neu", "0153", anhang("drop function public.athlet_gps_tag(uuid, date);")],
  ["M9", "0145: grant athlet_uebungen nur im Kommentar", "0145", ersetze("grant execute on function public.athlet_uebungen(uuid) to authenticated;", "-- grant execute on function public.athlet_uebungen(uuid) to authenticated;")],
  ["M10", "0153: exercise_in_use andere Argumentliste ohne grant", "0153", anhang("create or replace function public.exercise_in_use(p uuid, q int) returns boolean language sql stable security definer set search_path = public as $$ select public.is_strict_admin() $$;")],
  ["M11", "0153: revoke athlet_uebungen from authenticated", "0153", anhang("revoke execute on function public.athlet_uebungen(uuid) from authenticated;")],
  ["M12", "0153: alter function … security definer", "0153", anhang("alter function public.analytics_bucket_field(text) security definer;")],
  ["O1", "0145: Pruefaufruf aus athlet_uebung_saetze entfernt", "0145", (s) => { const t = s.replace(/(create or replace function public\.athlet_uebung_saetze\([\s\S]*?)where public\.can_view_player\(p_player\)/, "$1where true"); if (t === s) throw new Error("O1"); return t; }],
  ["O2", "0145: search_path aus athlet_uebungen", "0145", ersetze("set search_path = public", "")],
  ["O3", "0144: einziges grant exercise_in_use entfernt", "0144", ersetze("grant execute on function public.exercise_in_use(uuid) to authenticated, service_role;", "")],
  ["O4", "0142: revoke handle_new_user entfernt", "0142", ersetze("revoke execute on function public.handle_new_user() from public, anon, authenticated;", "")],
  ["O5", "0153: grant handle_new_user zurueck", "0153", anhang("grant execute on function public.handle_new_user() to authenticated;")],
  ["D1", "0153: grant handle_new_user nur im Kommentar", "0153", anhang("-- grant execute on function public.handle_new_user() to authenticated;")],
  ["D2", "0153: definer-Funktion prueft nur ueber betreute_spieler()", "0153", anhang("create or replace function public.nur_ueber_menge() returns setof uuid language sql stable security definer set search_path = public as $$ select p.id from public.training_plans p where p.player_id in (select public.betreute_spieler()) $$;")],
  // critical Runde 1 (mutanten.mjs), unveraendert
  ["R1", "0142: anon aus dem revoke von handle_new_user (anon nur ueber 0155 global)", "0142", ersetze("from public, anon, authenticated;", "from public, authenticated;")],
  ["R2", "0133: anon aus dem revoke von cycle_freigaben_aufraeumen", "0133", ersetze("from public, anon, authenticated;", "from public, authenticated;")],
  ["R3", "0138: lesbare_spieler fragt can_view_player nicht mehr", "0138", ersetze("where public.can_view_player(v.id)", "where true")],
  ["R4", "0161: neue create function definer ohne Pruefung", "0161", anhang("create function public.neu_x(p uuid) returns int language sql stable security definer set search_path = public as $$ select count(*)::int from public.profiles $$;\ngrant execute on function public.neu_x(uuid) to authenticated;")],
  ["R5", "0161: procedure definer ohne Pruefung, ohne search_path", "0161", anhang("create procedure public.neu_p(p uuid) language plpgsql security definer as $$ begin delete from public.profiles where id = p; end $$;\ngrant execute on procedure public.neu_p(uuid) to authenticated;")],
  ["R6", "0161: drop … cascade + neu exercise_in_use ohne grant", "0161", anhang(`drop function if exists public.exercise_in_use(uuid) cascade;\ncreate function public.exercise_in_use(e uuid) ${DEF_EIU}`)],
  ["R7", "0161: revoke execute on all functions from authenticated", "0161", anhang("revoke execute on all functions in schema public from authenticated;")],
  ["R8", "0161: grant fuer neue App-Funktion nur im Rumpf", "0161", anhang(`drop function public.exercise_in_use(uuid);\ncreate function public.exercise_in_use(e uuid) ${DEF_EIU}\ncreate function public.wartung_y() returns void language plpgsql security definer set search_path = public as $$ begin if public.is_strict_admin() then grant execute on function public.exercise_in_use(uuid) to authenticated; end if; end $$;\ngrant execute on function public.wartung_y() to service_role;`)],
  ["R9", "0161: Pruefname nur per perform (benannte Grenze)", "0161", anhang("create function public.neu_z(p uuid) returns bigint language plpgsql stable security definer set search_path = public as $$ begin perform public.can_view_player(p); return (select count(*) from public.profiles); end $$;\ngrant execute on function public.neu_z(uuid) to authenticated;")],
  ["R10", "0161: Leerraum nach public. in der Anlage", "0161", anhang("create function public. neu_w(p uuid) returns bigint language sql stable security definer as $$ select count(*) from public.profiles $$;\ngrant execute on function public.neu_w(uuid) to authenticated;")],
  ["R11", "0144: grant all statt grant execute (richtig: still)", "0144", ersetze("grant execute on function public.exercise_in_use(uuid) to", "grant all on function public.exercise_in_use(uuid) to")],
  ["R12", "0144: grant ohne Schema (richtig: still)", "0144", ersetze("grant execute on function public.exercise_in_use(uuid) to", "grant execute on function exercise_in_use(uuid) to")],
  // storage 2: die Befunde an echten Dateien
  ["N1", "F2: 0161 drop und Neuanlage handle_new_user ohne revoke", "0161", anhang("drop function public.handle_new_user();\ncreate function public.handle_new_user() returns trigger language plpgsql security definer set search_path = public as $$ begin return new; end $$;")],
  ["N2", "F2: 0142 revoke entfernt, globaler Entzug an anon und authenticated am Anfang von 0001 (vor der ersten Anlage, 0001)", "0142", ersetze("revoke execute on function public.handle_new_user() from public, anon, authenticated;", "")],
  // Erster Entwurf von N2b entzog global auch authenticated: Dann war
  // Abschnitt 2 fuer jede App-Funktion zu Recht rot (v1 und v2 gleich), und
  // die Mutante sagte nichts ueber den Triggerzweig.
  ["N2b", "F2: 0142 ohne anon, globaler Entzug nur an anon am Ende von 0139 (nach der ersten Anlage; 0140 ist create or replace; richtig: still)", "0142", ersetze("from public, anon, authenticated;", "from public, authenticated;")],
  ["N3", "F3: 0161 alter procedure … security definer", "0161", anhang("alter procedure public.neu_q() security definer;")],
  ["N4", "F3: 0161 procedure definer mit search_path, ohne Pruefung", "0161", anhang("create procedure public.neu_r(p uuid) language plpgsql security definer set search_path = public as $$ begin delete from public.profiles where id = p; end $$;\ngrant execute on procedure public.neu_r(uuid) to authenticated;")],
  ["N5", "F5: 0161 lesbare_spieler_kraft mit geleertem Rumpf", "0161", anhang("create or replace function public.lesbare_spieler_kraft() returns setof uuid language sql stable security definer set search_path = public as $$ select id from public.profiles $$;\ngrant execute on function public.lesbare_spieler_kraft() to authenticated;")],
  ["N6", "F6: 0161 exercise_in_use neu mit char(3), grant mit character (richtig: still)", "0161", anhang(`drop function public.exercise_in_use(uuid);\ncreate function public.exercise_in_use(e uuid, p_c char(3) default null) ${DEF_EIU}\ngrant execute on function public.exercise_in_use(uuid, character) to authenticated;`)],
  ["N7", "F6: 0161 exercise_in_use neu mit int[] default array[1,2] (richtig: still)", "0161", anhang(`drop function public.exercise_in_use(uuid);\ncreate function public.exercise_in_use(e uuid, p_n int[] default array[1,2]) ${DEF_EIU}\ngrant execute on function public.exercise_in_use(uuid, integer[]) to authenticated;`)],
  ["N8", "F4-3: 0161 Leerraum um den Punkt, definer ohne search_path", "0161", anhang("create or replace function public . neu_s(p uuid) returns int language sql security definer as $$ select 1 where public.can_view_player(p) $$;\ngrant execute on function public.neu_s(uuid) to authenticated;")],
  ["N9", "F2/F4-2: 0161 Trigger-revoke nur im Rumpf (0142-revoke entfernt)", "0142", ersetze("revoke execute on function public.handle_new_user() from public, anon, authenticated;", "create function public.w_t() returns void language plpgsql security definer set search_path = public as $$ begin if public.is_strict_admin() then revoke execute on function public.handle_new_user() from public, anon, authenticated; end if; end $$;\ngrant execute on function public.w_t() to service_role;")],
];
// N2 und N2b brauchen eine zweite Datei: den globalen Entzug.
const zusatz = {
  N2: ["0001", (s) => `revoke all on all routines in schema public from anon, authenticated;\n${s}`],
  N2b: ["0139", anhang("revoke all on all routines in schema public from anon;")],
};

const out = [];
const basis = ["vor.mjs", "v1.mjs", "v2.mjs"].map(lauf);
out.push(`BASIS (unveraenderte Kopie): vor exit ${basis[0].code} „${basis[0].letzte}“ · v1 exit ${basis[1].code} „${basis[1].letzte}“ · v2 exit ${basis[2].code} „${basis[2].letzte}“`);
for (const [id, was, nr, fn] of mutanten) {
  const ziele = [[nr, fn], ...(zusatz[id] ? [zusatz[id]] : [])];
  const originale = ziele.map(([n]) => { const p = join(mig, datei(n)); return [p, readFileSync(p, "utf8")]; });
  try {
    ziele.forEach(([, f], i) => writeFileSync(originale[i][0], f(originale[i][1])));
    out.push("", `${id} — ${was}`);
    for (const v of ["vor.mjs", "v1.mjs", "v2.mjs"]) {
      const r = lauf(v);
      out.push(`  ${v.replace(".mjs", "")}: exit ${r.code} „${r.letzte}“`);
      for (const z of r.fails) out.push(`    ${z}`);
    }
  } finally {
    for (const [p, s] of originale) writeFileSync(p, s);
  }
}

// Mutanten der neuen Pruefung selbst (echte Migrationen unveraendert).
const S = [
  ["S1", "drop … cascade wird nicht verstanden", "(?:\\s+(?:cascade|restrict))?\\s*$/i))) {\n      neueAnweisung(\"drop\"", "\\s*$/i))) {\n      neueAnweisung(\"drop\""],
  ["S2", "grant auf anderes Schema zaehlt", "if (!r || (r[1] && r[1].toLowerCase() !== \"public\")) return null;", "if (!r) return null;"],
  ["S3", "on all functions in JEDEM Schema zaehlt", "return alle[2].split(\",\").some((x) => x.trim().toLowerCase() === \"public\") ? [{ alle: true, nur: nur[alle[1].toLowerCase()] }] : [];", "return [{ alle: true, nur: nur[alle[1].toLowerCase()] }];"],
  ["S4", "eigener Name zaehlt als Pruefung", "const ohneNamen = rumpf.replace(new RegExp(`\\\\b${name}\\\\b`, \"gi\"), \"\");", "const ohneNamen = rumpf;"],
  ["S5", "Pruefnamen ohne Wortgrenze", "const wort = (namen) => new RegExp(`\\\\b(?:${namen.join(\"|\")})\\\\b`, \"i\");", "const wort = (namen) => new RegExp(`(?:${namen.join(\"|\")})`, \"i\");"],
  ["S6", "Trigger: globaler Entzug zaehlt nicht", "if (!e.imRumpf) for (const r of e.rollen) st.entzogen.add(r);", "if (!e.imRumpf && !e.ziele.some((z) => z.alle)) for (const r of e.rollen) st.entzogen.add(r);"],
  ["S7", "nicht schliessendes Marken-Zitat: Rumpf bis Dateiende", "    if (rumpfEnde < 0) {\n      fehler.push(`${f}: Funktion ${name}: Dollar-Zitat ${marke} schliesst nicht`);\n      break;\n    }", "    if (false) {}"],
  ["U1", "grant im Rumpf zaehlt wieder (F4-2)", "    if (e.art === \"grant\" && e.imRumpf) continue;", ""],
  ["U2", "Trigger: revoke im Rumpf zaehlt (F2)", "if (!e.imRumpf) for (const r of e.rollen) st.entzogen.add(r);", "for (const r of e.rollen) st.entzogen.add(r);"],
  ["U3", "drop im Rumpf wie echter drop", "      if (e.art === \"drop\" && e.imRumpf) Object.assign(st, { auth: false, pub: false, verlust: wo, entzogen: new Set() });\n      else if", "      if"],
  ["U4", "Trigger: jeder revoke zaehlt, auch vor der letzten Neuanlage (wie v1)", "    if (!st.entzogen.has(\"anon\") || !st.entzogen.has(\"authenticated\"))", "    const alleRv = new Set(anweisungen.filter((a) => a.art === \"revoke\" && !a.imRumpf && a.ziele.some((z) => trifft(z, st.name))).flatMap((a) => a.rollen));\n    if (!alleRv.has(\"anon\") || !alleRv.has(\"authenticated\"))"],
  ["U5", "all procedures trifft auch Funktionen", "? z.nur == null || z.nur === st.routine", "? true"],
  ["U6", "procedure nicht gelesen", "(?:or\\s+replace\\s+)?(function|procedure)\\s+(?:public\\s*\\.\\s*)?(\\w+)", "(?:or\\s+replace\\s+)?(function)\\s+(?:public\\s*\\.\\s*)?(\\w+)"],
  ["U7", "alter procedure nicht gelesen", "/\\balter\\s+(?:function|routine|procedure)\\s+\\S+/i", "/\\balter\\s+(?:function|routine)\\s+\\S+/i"],
  ["U8", "Abschnitt 2/3: kein Leerraum um den Punkt", "(function|procedure)\\s+(?:public\\s*\\.\\s*)?(\\w+)", "(function|procedure)\\s+(?:public\\.)?(\\w+)"],
  ["U9", "Abschnitt 5: kein Leerraum um den Punkt", "/create\\s+(?:or\\s+replace\\s+)?function\\s+(?:public\\s*\\.\\s*)?(\\w+)\\s*\\(/gi", "/create\\s+(?:or\\s+replace\\s+)?function\\s+(?:public\\.)?(\\w+)\\s*\\(/gi"],
  ["U10", "eckige Klammern nicht gezaehlt", "if (s[i] === \"(\" || s[i] === \"[\") tiefe++;\n    else if (s[i] === \")\" || s[i] === \"]\") tiefe--;", "if (s[i] === \"(\") tiefe++;\n    else if (s[i] === \")\") tiefe--;"],
  ["U11", "char ohne Alias", "[\"char\", \"character\"], ", ""],
  ["U12", "drop procedure nicht gelesen", "/\\bdrop\\s+(?:function|routine|procedure)\\s+", "/\\bdrop\\s+(?:function|routine)\\s+"],
];
out.push("", "MUTANTEN DER NEUEN PRUEFUNG (echte Migrationen unveraendert):");
for (const [id, was, alt, neu] of S) {
  const t = V2.replace(alt, () => neu);
  if (t === V2) { out.push(`${id} — ${was}: ERSETZUNG OHNE WIRKUNG`); continue; }
  writeFileSync(join(kopie, "scripts/s.mjs"), t);
  const r = lauf("s.mjs");
  out.push(`${id} — ${was}: exit ${r.code} „${r.letzte}“`);
  for (const z of r.fails) out.push(`    ${z}`);
}
const nachher = lauf("v2.mjs");
out.push("", `NACHHER: v2 exit ${nachher.code} „${nachher.letzte}“`);
writeFileSync(join(scratch, "vergleich-2-ausgabe.txt"), `${out.join("\n")}\n`);
console.log(out.join("\n"));
