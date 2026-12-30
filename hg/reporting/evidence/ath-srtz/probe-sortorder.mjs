// Probe (critical ath-srtz, Planpruefung Runde 1): Landen Alternativen bei
// doppeltem sort_order an der falschen Uebung? Laeuft copyTemplateDay und
// applyTemplateDay (lib/plans/applyTemplate) gegen die Attrappe aus
// scripts/test-zeichen-kopierwege.mjs (Zeilen 513-628, hier gekuerzt
// uebernommen). Aendert nichts im Projekt.
//   node probe-sortorder.mjs <worktree>
import { readFileSync, statSync } from "node:fs";
import { join, resolve } from "node:path";
import { createRequire } from "node:module";

const root = resolve(process.argv[2]);
const require = createRequire(join(root, "package.json"));
const ts = require("typescript");
const Module = require("node:module");
Module._extensions[".ts"] = (m, datei) =>
  m._compile(ts.transpileModule(readFileSync(datei, "utf8"), { fileName: datei, compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true } }).outputText, datei);
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) {
    const basis = join(root, "src", r.slice(2));
    for (const k of [`${basis}.ts`, `${basis}.tsx`, join(basis, "index.ts")]) try { if (statSync(k).isFile()) return k; } catch {}
  }
  return origResolve.call(this, r, ...rest);
};

let neuNr = 0;
function attrappe(tab) {
  return {
    rpc: async () => ({ data: null, error: null }),
    from(table) {
      const st = { op: "select", cols: "*", filter: [], order: [], range: null };
      const run = () => {
        tab[table] ??= [];
        if (st.op === "insert") {
          // Eindeutigkeit (training_exercise_id|template_exercise_id, exercise_id) wie 0009/0022
          const z = st.werte.map((w) => ({ ...w, id: w.id ?? `neu-${++neuNr}` }));
          if (/alternatives$/.test(table)) {
            const fk = table.startsWith("template") ? "template_exercise_id" : "training_exercise_id";
            const seen = new Set(tab[table].map((r) => `${r[fk]}|${r.exercise_id}`));
            for (const r of z) { const k = `${r[fk]}|${r.exercise_id}`; if (seen.has(k)) return { data: null, error: { message: `duplicate key value violates unique constraint (${k})`, code: "23505" } }; seen.add(k); }
          }
          tab[table].push(...z);
          return { data: st.zurueck ? (st.single ? { ...z[0] } : z.map((r) => ({ ...r }))) : null, error: null };
        }
        const treffer = tab[table].filter((r) => st.filter.every((f) => f(r)));
        if (st.op === "update") { for (const r of treffer) Object.assign(r, st.werte[0]); return { data: null, count: treffer.length, error: null }; }
        if (st.op === "delete") { tab[table] = tab[table].filter((r) => !treffer.includes(r)); return { data: null, count: treffer.length, error: null }; }
        let rows = treffer;
        if (st.head) return { data: null, count: rows.length, error: null };
        if (st.order.length) rows = [...rows].sort((a, b) => { for (const k of st.order) if (a[k] !== b[k]) return (a[k] ?? "") < (b[k] ?? "") ? -1 : 1; return 0; });
        const [von, bis] = st.range ?? [0, 999];
        rows = rows.slice(von, bis + 1).map((r) => ({ ...r }));
        if (st.single) return { data: rows[0] ?? null, error: null };
        return { data: rows, error: null };
      };
      const api = {
        select(cols, o) { if (st.op !== "select") { st.zurueck = true; return api; } st.cols = cols ?? "*"; st.head = !!o?.head; return api; },
        insert(w) { st.op = "insert"; st.werte = Array.isArray(w) ? w : [w]; return api; },
        upsert(w) { st.op = "insert"; st.werte = Array.isArray(w) ? w : [w]; return api; },
        update(w) { st.op = "update"; st.werte = [w]; return api; },
        delete() { st.op = "delete"; return api; },
        eq(k, v) { st.filter.push((r) => r[k] === v); return api; },
        in(k, v) { const s = new Set(v); st.filter.push((r) => s.has(r[k])); return api; },
        is(k, v) { st.filter.push((r) => (v === null ? r[k] == null : r[k] === v)); return api; },
        gte() { return api; }, lte() { return api; }, gt() { return api; }, neq() { return api; }, not() { return api; },
        or(a) { const t = a.split(",").map((x) => x.split(".")); st.filter.push((r) => t.some(([k, op, v]) => (op === "is" && v === "null" ? r[k] == null : op === "eq" && String(r[k]) === v))); return api; },
        order(k) { st.order.push(k); return api; },
        range(a, b) { st.range = [a, b]; return api; },
        limit(n) { st.range = [0, n - 1]; return api; },
        maybeSingle() { st.single = true; return api; },
        single() { st.single = true; return api; },
        then(ok, nein) { return Promise.resolve(run()).then(ok, nein); },
      };
      return api;
    },
  };
}

let db = null;
const ERSATZ = {
  "next/cache": { revalidatePath() {} },
  "@/lib/supabase/server": { createClient: () => db, createAdminClient: () => db },
  "@/lib/auth": {
    requireManagerWrite: async () => ({ id: "ich", role: "athletic_trainer", club_id: "verein", team_id: "team" }),
    requireManager: async () => ({ id: "ich", role: "athletic_trainer", club_id: "verein", team_id: "team" }),
    requireAdmin: async () => ({ id: "ich", role: "admin" }),
  },
  "@/lib/auth/teamZugangServer": { darfAthlet: async () => true, darfAthleten: async () => true },
};
const origLoad = Module._load;
Module._load = function (r, ...rest) { return ERSATZ[r] ?? origLoad.call(this, r, ...rest); };
const echterPlanZugang = require(join(root, "src/lib/auth/planZugang.ts"));
ERSATZ["@/lib/auth/planZugang"] = { ...echterPlanZugang, pruefePlanZugang: async () => ({ ok: true, ausgelasseneMitglieder: 0, ausgelassenePlaene: 0 }) };
const templates = require(join(root, "src/app/admin/templates/actions.ts"));

// Quelle: zwei Uebungen mit demselben sort_order 1 (entsteht heute: A,B,C
// angelegt (0,1,2), A geloescht, D angelegt → count = 2 → D bekommt 2 wie C;
// hier vereinfacht 1/1). E1 (Kniebeuge) hat Alternative ALT1, E2 (Bankdruecken) ALT2.
function welt() {
  return {
    templates: [
      { id: "q", name: "Q", kind: "day", owner_id: "ich", anchor: "weekday" },
      { id: "z", name: "Z", kind: "day", owner_id: "ich", anchor: "weekday" },
    ],
    template_days: [
      { id: "td-q", template_id: "q", week: 1, weekday: 1, unit_no: 1, unit_symbol: null, note: null },
      { id: "td-z", template_id: "z", week: 1, weekday: 1, unit_no: 1, unit_symbol: null, note: null },
    ],
    template_exercises: [
      { id: "E1", template_day_id: "td-q", exercise_id: "KNIEBEUGE", sort_order: 1, sets: 3, is_warmup: false },
      { id: "E2", template_day_id: "td-q", exercise_id: "BANKDRUECKEN", sort_order: 1, sets: 3, is_warmup: false },
    ],
    template_exercise_alternatives: [
      { id: "a1", template_exercise_id: "E1", exercise_id: "ALT1" },
      { id: "a2", template_exercise_id: "E2", exercise_id: "ALT2" },
    ],
  };
}
const zeige = (t) => {
  const ex = t.template_exercises.filter((e) => e.template_day_id === "td-z");
  return ex.map((e) => `${e.exercise_id}: [${t.template_exercise_alternatives.filter((a) => a.template_exercise_id === e.id).map((a) => a.exercise_id).join(", ")}]`).join(" · ");
};

{
  const t = welt();
  db = attrappe(t);
  const r = await templates.copyTemplateDay("q", 1, "z", 1, 1, 1);
  console.log("copyTemplateDay, verschiedene Alternativen:", JSON.stringify(r), "→", zeige(t));
}
{
  const t = welt();
  t.template_exercise_alternatives[1].exercise_id = "ALT1"; // beide haben dieselbe Alternative
  db = attrappe(t);
  const r = await templates.copyTemplateDay("q", 1, "z", 1, 1, 1);
  console.log("copyTemplateDay, gleiche Alternative an beiden:", JSON.stringify(r), "→", zeige(t));
}
{
  // Entsteht der doppelte Wert heute? Drei Uebungen anlegen, die erste
  // loeschen, eine vierte anlegen – ueber die echten Aktionen.
  const t = welt();
  t.template_exercises = [];
  t.template_exercise_alternatives = [];
  t.exercises = [];
  db = attrappe(t);
  for (const x of ["A", "B", "C"]) await templates.addTemplateExercise("z", 1, x);
  const a = t.template_exercises.find((e) => e.exercise_id === "A");
  const rm = await templates.removeTemplateExercise("z", a.id);
  await templates.addTemplateExercise("z", 1, "D");
  console.log("Anlegen A,B,C · A loeschen (", JSON.stringify(rm), ") · D anlegen →",
    t.template_exercises.map((e) => `${e.exercise_id}:${e.sort_order}`).join(" "));
}
{
  // Gegenprobe: eindeutige sort_order 0/1
  const t = welt();
  t.template_exercises[0].sort_order = 0;
  db = attrappe(t);
  const r = await templates.copyTemplateDay("q", 1, "z", 1, 1, 1);
  console.log("Gegenprobe copyTemplateDay, sort_order 0/1:", JSON.stringify(r), "→", zeige(t));
}
