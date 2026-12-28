// Gegenprobe zu C2–C6: Dieselben Mutanten der Pruefung gegen echte Migrationen mit
// einer Anweisung ueber mehrere Zeilen. v2 muss rot sein; bleibt die Mutante gruen,
// haengt das Lesen mehrzeiliger Anweisungen an einer Stelle, die kein Fall festhaelt.
import { lade, quelle, migrationen, appRuft } from "./lade.mjs";

const mig = migrationen();
const ruft = appRuft();
const an = (text) => mig.map((d) => d.f.startsWith("0161") ? { f: d.f, s: `${d.s}\n${text}\n` } : d);
const NEU = "create function public.exercise_in_use(p uuid) returns boolean language sql security definer set search_path = public as $$ select public.is_strict_admin() $$;";
const X = {
  "X12 drop ueber Zeilen, neu ohne grant": an(`drop\nfunction public.exercise_in_use(\n  uuid\n);\n${NEU}`),
  "X13 revoke ueber Zeilen von authenticated": an("revoke\nexecute on function public.exercise_in_use(\n  uuid\n) from authenticated;"),
  "X14 alter ueber Zeilen: security definer": an("alter\nfunction public.exercise_in_use(uuid) security definer;"),
};
const M = {
  v2: [],
  "C2 drop-Ziel ohne Zeilenumbruch": [["(?:if\\s+exists\\s+)?([\\s\\S]+?)", "(?:if\\s+exists\\s+)?(.+?)"]],
  "C3 revoke-Objekt ohne Zeilenumbruch": [["\\s+on\\s+([\\s\\S]+?)\\s+from\\s+([\\s\\S]+?)\\s*$", "\\s+on\\s+(.+?)\\s+from\\s+(.+?)\\s*$"]],
  "C4 drop mit einem Leerzeichen": [["/\\bdrop\\s+(?:function|routine|procedure)\\s+", "/\\bdrop (?:function|routine|procedure) "]],
  "C5 revoke mit einem Leerzeichen": [["/\\brevoke\\s+(grant\\s+option\\s+for\\s+)?(?:execute|all(?:\\s+privileges)?)\\s+on\\s+", "/\\brevoke (grant option for )?(?:execute|all(?: privileges)?) on "]],
  "C6 alter mit einem Leerzeichen": [["/\\balter\\s+(?:function|routine|procedure)\\s+\\S+/i", "/\\balter (?:function|routine|procedure) \\S+/i"]],
};
for (const [mn, edits] of Object.entries(M)) {
  const p = lade(quelle("v2"), edits);
  const zeile = Object.entries(X).map(([xn, m]) => `${xn.slice(0, 3)}=${p.pruefeFunktionen(m, ruft).length ? "rot" : "GRUEN"}`);
  console.log(`${mn.padEnd(40)} ${zeile.join("  ")}`);
}
