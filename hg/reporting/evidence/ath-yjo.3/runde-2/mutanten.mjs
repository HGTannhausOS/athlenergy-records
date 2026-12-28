// Eigene Mutanten, Runde 2. Alles im Speicher: Migrationen und Pruefung werden
// als Text gelesen und nur hier veraendert; der Worktree bleibt unberuehrt.
//  C…: Mutanten der Pruefung (v2), je ein Lauf: Selbsttest + echte Migrationen.
//  X…: Mutanten der echten Migrationen, v1 und v2 nacheinander.
import { lade, quelle, migrationen, appRuft } from "./lade.mjs";

const mig = migrationen();
const ruft = appRuft();
const kurz = (a) => a.map((z) => z.replace(/\s+/g, " ").slice(0, 230));

// ---------- C: Pruefung mutiert ----------
const C = [
  ["C1 create or replace setzt die gezaehlten revoke zurueck (strenger)",
    [["Object.assign(stand.get(k), { routine: e.routine, kopf: e.kopf, f: e.f });",
      "Object.assign(stand.get(k), { routine: e.routine, kopf: e.kopf, f: e.f, entzogen: new Set() });"]]],
  ["C2 drop-Ziel ohne Zeilenumbruch ([\\s\\S] → .)",
    [["(?:if\\s+exists\\s+)?([\\s\\S]+?)", "(?:if\\s+exists\\s+)?(.+?)"]]],
  ["C3 revoke-Objekt ohne Zeilenumbruch",
    [["\\s+on\\s+([\\s\\S]+?)\\s+from\\s+([\\s\\S]+?)\\s*$", "\\s+on\\s+(.+?)\\s+from\\s+(.+?)\\s*$"]]],
  ["C4 drop: nur ein Leerzeichen zwischen den Woertern",
    [["/\\bdrop\\s+(?:function|routine|procedure)\\s+", "/\\bdrop (?:function|routine|procedure) "]]],
  ["C5 revoke: nur ein Leerzeichen zwischen den Woertern",
    [["/\\brevoke\\s+(grant\\s+option\\s+for\\s+)?(?:execute|all(?:\\s+privileges)?)\\s+on\\s+", "/\\brevoke (grant option for )?(?:execute|all(?: privileges)?) on "]]],
  ["C6 alter: nur ein Leerzeichen",
    [["/\\balter\\s+(?:function|routine|procedure)\\s+\\S+/i", "/\\balter (?:function|routine|procedure) \\S+/i"]]],
  ["C7 Triggerzweig: kopf nur aus der ersten Anlage",
    [["Object.assign(stand.get(k), { routine: e.routine, kopf: e.kopf, f: e.f });",
      "Object.assign(stand.get(k), { routine: e.routine, kopf: stand.get(k).kopf ?? e.kopf, f: e.f });"]]],
  ["C8 Triggerzweig: Funktion ohne returns trigger in der letzten Fassung bleibt Trigger (kopf aller Anlagen)",
    [["Object.assign(stand.get(k), { routine: e.routine, kopf: e.kopf, f: e.f });",
      "Object.assign(stand.get(k), { routine: e.routine, kopf: (stand.get(k).kopf ?? \"\") + \" \" + e.kopf, f: e.f });"]]],
  ["C9 imRumpf nur fuer den ersten Rumpf der Datei",
    [["const imRumpf = (p) => funktionen.some((fn) => p >= fn.rumpfStart && p < fn.rumpfEnde);",
      "const imRumpf = (p) => funktionen.slice(0, 1).some((fn) => p >= fn.rumpfStart && p < fn.rumpfEnde);"]]],
];
console.log("=== C: Mutanten der Pruefung (v2) ===");
for (const [name, edits] of C) {
  const x = lade(quelle("v2"), edits);
  const rot = x.selbsttest();
  const f = x.pruefeFunktionen(mig, ruft);
  console.log(`\n${name}\n  Selbsttest rot: ${rot.length}${rot.length ? "\n    " + kurz(rot).join("\n    ") : ""}\n  echter Lauf: ${f.length}${f.length ? "\n    " + kurz(f).join("\n    ") : ""}`);
}

// ---------- X: Migrationen mutiert ----------
const ersetze = (datei, alt, neu) => (m) => m.map((d) => {
  if (!d.f.startsWith(datei)) return d;
  if (d.s.split(alt).length !== 2) throw new Error(`${datei}: ${alt.slice(0, 50)} nicht genau einmal`);
  return { f: d.f, s: d.s.replace(alt, () => neu) };
});
const anhaengen = (datei, text) => (m) => m.map((d) => d.f.startsWith(datei) ? { f: d.f, s: `${d.s}\n${text}\n` } : d);
const kette = (...fs) => (m) => fs.reduce((a, f) => f(a), m);

const R133 = "revoke execute on function public.cycle_freigaben_aufraeumen() from public, anon, authenticated;";
const C133 = "create or replace function public.cycle_freigaben_aufraeumen()";
const R142 = "revoke execute on function public.handle_new_user() from public, anon, authenticated;";
const NEU_HNU = "drop function public.handle_new_user() cascade;\ncreate function public.handle_new_user() returns trigger language plpgsql security definer set search_path = public as $$ begin return new; end $$;";
const X = [
  ["X1 0133: revoke vor die Anlage derselben Datei verschoben",
    kette(ersetze("0133", R133, ""), ersetze("0133", C133, `${R133}\n${C133}`))],
  ["X2 0142: authenticated aus dem revoke von handle_new_user",
    ersetze("0142", R142, R142.replace(", authenticated", ""))],
  ["X3 0161: create or replace handle_new_user (heil, muss still bleiben)",
    anhaengen("0161", "create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path = public as $$ begin return new; end $$;")],
  ["X4 0142: revoke ueber Zeilen, Tabs und GROSS geschrieben (heil)",
    ersetze("0142", R142, "REVOKE\n\tEXECUTE   ON\n  FUNCTION public.handle_new_user()\n  FROM public,\n  anon,\n  authenticated;")],
  ["X5 dasselbe, ohne authenticated",
    ersetze("0142", R142, "REVOKE\n\tEXECUTE   ON\n  FUNCTION public.handle_new_user()\n  FROM public,\n  anon;")],
  ["X6 0161: drop+Neuanlage handle_new_user, revoke nur im Rumpf einer Funktion in anderem Schema",
    anhaengen("0161", `${NEU_HNU}\ncreate function rechte_sicherung.w() returns void language plpgsql as $$ begin revoke execute on function public.handle_new_user() from public, anon, authenticated; end $$;`)],
  ["X7 0161: drop+Neuanlage exercise_in_use, grant nur im Rumpf einer Funktion in anderem Schema",
    anhaengen("0161", "drop function public.exercise_in_use(uuid);\ncreate function public.exercise_in_use(p uuid) returns boolean language sql security definer set search_path = public as $$ select public.is_strict_admin() $$;\ncreate function rechte_sicherung.w() returns void language plpgsql as $$ begin grant execute on function public.exercise_in_use(uuid) to authenticated; end $$;")],
  ["X8 0161: drop exercise_in_use ueber zwei Zeilen, neu ohne grant",
    anhaengen("0161", "drop function if exists\n  public.exercise_in_use(uuid)\n  cascade;\ncreate function public.exercise_in_use(p uuid) returns boolean language sql security definer set search_path = public as $$ select public.is_strict_admin() $$;")],
  ["X9 0161: revoke execute ueber zwei Zeilen von authenticated (exercise_in_use)",
    anhaengen("0161", "revoke execute on function\n  public.exercise_in_use(uuid)\n  from authenticated;")],
  ["X10 0161: drop+Neuanlage handle_new_user, revoke im do-Block danach (heil)",
    anhaengen("0161", `${NEU_HNU}\ndo $$ begin revoke execute on function public.handle_new_user() from public, anon, authenticated; end $$;`)],
  ["X11 0161: revoke an anon/authenticated nur ueber all procedures (Trigger braucht function)",
    kette(ersetze("0142", R142, ""), anhaengen("0161", "revoke all on all procedures in schema public from anon, authenticated;"))],
];
console.log("\n=== X: Mutanten der echten Migrationen ===");
const v1 = lade(quelle("v1"));
const v2 = lade(quelle("v2"));
for (const [name, mut] of X) {
  const m = mut(mig);
  const a = v1.pruefeFunktionen(m, ruft);
  const b = v2.pruefeFunktionen(m, ruft);
  console.log(`\n${name}\n  v1: ${a.length}${a.length ? "\n    " + kurz(a).join("\n    ") : ""}\n  v2: ${b.length}${b.length ? "\n    " + kurz(b).join("\n    ") : ""}`);
}
