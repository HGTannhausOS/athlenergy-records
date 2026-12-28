// Echte Mutanten fuer den statischen Test (test-migrations.mjs, Abschnitt 8): nimmt dessen
// Funktionen WOERTLICH aus der Datei (Text von Zeile `const nurCode` bis `const nurCodeOhneQuotes`,
// `function teileOben`, und Abschnitt 8 von `function leseVerweis` bis vor den Selbsttest), laeuft
// ueber alle echten Migrationen plus eine erfundene Datei 0168 und gibt die Meldungen aus.
// Der Migrationsordner bleibt unberuehrt.
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-j84/";
const t = readFileSync(WT + "scripts/test-migrations.mjs", "utf8");
const zwischen = (a, b) => { const i = t.indexOf(a); const j = t.indexOf(b, i); if (i < 0 || j < 0) throw new Error(`nicht gefunden: ${a}`); return t.slice(i, j); };
const teile = [
  zwischen("const nurCode = ", "\nconst nurCodeOhneQuotes"),
  zwischen("const nurCodeOhneQuotes", "\n") ,
  zwischen("function teileOben(", "\nfunction argTypen("),
  zwischen("function leseVerweis(", "// Selbsttest wie in Abschnitt 4 bis 7"),
];
const mod = `import { CASCADE, SET_NULL, HALTEN, VORLAGEN_ERLAUBT } from ${JSON.stringify(pathToFileURL(WT + "scripts/sicherheit/loeschregeln.mjs").href)};
const LOESCHLISTE = { CASCADE, SET_NULL, HALTEN, VORLAGEN_ERLAUBT };
${teile.join("\n")}
export { pruefeLoeschregeln, fremdschluesselEndstand };`;
const modDatei = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-j84/storage/ms-auszug.mjs";
writeFileSync(modDatei, mod);
const { pruefeLoeschregeln, fremdschluesselEndstand } = await import(pathToFileURL(modDatei).href);
const dir = join(WT, "supabase/migrations");
const all = readdirSync(dir).filter((f) => f.endsWith(".sql")).sort().map((f) => ({ f, s: readFileSync(join(dir, f), "utf8") }));
const fall = (name, s) => {
  const f = pruefeLoeschregeln(s == null ? all : [...all, { f: "0168_mutante.sql", s }]);
  console.log(`${name}: ${f.length === 0 ? "keine Meldung" : f.join(" | ")}`);
};
const n = [...fremdschluesselEndstand(all).values()].filter((v) => v.ziel === "profiles");
console.log(`Endstand: ${n.length} Schluessel auf profiles; cascade ${n.filter((v) => v.regel === "cascade").length}, no action ${n.filter((v) => v.regel === "no action").length}, set null ${n.filter((v) => v.regel === "set null").length}`);
fall("HEIL (echte Migrationen)", null);
fall("MS-1 injury_notes.author_id zurueck auf cascade", "alter table public.injury_notes drop constraint injury_notes_author_id_fkey, add constraint injury_notes_author_id_fkey foreign key (author_id) references public.profiles (id) on delete cascade;");
fall("MS-2 neue Tabelle, Spalte mit fremdem Namen, cascade", "create table public.zz_befund (id uuid primary key, x uuid references public.profiles(id) on delete cascade);");
fall("MS-3 physio_appointments.physio_id nicht aufschiebbar", "alter table public.physio_appointments drop constraint physio_appointments_physio_id_fkey,\n  add constraint physio_appointments_physio_id_fkey foreign key (physio_id) references public.profiles (id);");
fall("MS-4 rehab_goals.test_def_id auf cascade", "alter table public.rehab_goals drop constraint rehab_goals_test_def_id_fkey, add constraint rehab_goals_test_def_id_fkey foreign key (test_def_id) references public.rehab_test_defs (id) on delete cascade;");
