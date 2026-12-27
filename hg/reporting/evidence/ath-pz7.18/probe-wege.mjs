// Probe critical ath-pz7.18 Runde 1a: die von backend als ungetestet genannten
// Wege gegen eine Attrappe mit verschachtelten Selects. Je Weg ein gesperrter
// Athlet (A, Anna) und ein freier (B, Ben). Ausgabe: was geschrieben wurde.
// Nur in der Kopie im Scratch, nie im Projekt.
import { readFileSync } from "node:fs";
import ts from "typescript";
import { join, resolve } from "node:path";
import { createRequire } from "node:module";

const root = resolve(import.meta.dirname, "..");
const require = createRequire(import.meta.url);
const Module = require("node:module");
Module._extensions[".ts"] = (m, datei) =>
  m._compile(
    ts.transpileModule(readFileSync(datei, "utf8"), {
      fileName: datei,
      compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020, esModuleInterop: true, jsx: ts.JsxEmit.React },
    }).outputText,
    datei
  );
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) return origResolve.call(this, join(root, "src", r.slice(2)), ...rest);
  return origResolve.call(this, r, ...rest);
};
let db = null;
let darf = true;
const ERSATZ = {
  "next/cache": { revalidatePath() {} },
  "@/lib/supabase/server": { createClient: () => db, createAdminClient: () => db },
  "@/lib/auth": {
    requireManagerWrite: async () => ({ id: "trainer", role: "athletic_trainer" }),
    requireManager: async () => ({ id: "trainer", role: "admin" }),
    requireAdmin: async () => ({ id: "trainer", role: "admin" }),
  },
  "@/lib/auth/teamZugangServer": { darfAthlet: async () => darf, darfAthleten: async () => darf },
};
const origLoad = Module._load;
Module._load = function (r, ...rest) {
  return ERSATZ[r] ?? origLoad.call(this, r, ...rest);
};

// ---------- Attrappe (aus test-belegung.mjs, plus verschachtelte Selects) ----------
const PAGE = 1000;
const KASKADE = {
  training_plans: [["training_days", "plan_id"]],
  training_days: [["training_exercises", "day_id"], ["training_sessions", "day_id"], ["warmup_completions", "day_id"]],
  training_exercises: [
    ["training_logs", "training_exercise_id"],
    ["training_exercise_alternatives", "training_exercise_id"],
    ["training_notes", "training_exercise_id"],
    ["exercise_selections", "training_exercise_id"],
  ],
  // 0001/0009/0023/0029: alles mit exercise_id hängt per Cascade an exercises.
  exercises: [
    ["training_exercises", "exercise_id"], ["estimated_1rm", "exercise_id"], ["exercise_selections", "exercise_id"],
    ["training_exercise_alternatives", "exercise_id"], ["exercise_settings", "exercise_id"],
  ],
};
const FK = { training_days: "day_id", training_plans: "plan_id", training_exercises: "training_exercise_id", exercises: "exercise_id" };
function loesche(t, table, zeilenId) {
  for (const [kind, spalte] of KASKADE[table] ?? [])
    for (const r of (t[kind] ?? []).filter((x) => x[spalte] === zeilenId)) loesche(t, kind, r.id);
  t[table] = (t[table] ?? []).filter((r) => r.id !== zeilenId);
}
function teile(s) {
  const out = []; let tiefe = 0, cur = "";
  for (const c of s) {
    if (c === "(") tiefe++;
    if (c === ")") tiefe--;
    if (c === "," && tiefe === 0) { out.push(cur.trim()); cur = ""; } else cur += c;
  }
  if (cur.trim()) out.push(cur.trim());
  return out;
}
function projiziere(t, table, r, cols) {
  if (cols === "*") return { ...r };
  const o = {};
  for (const p of teile(cols)) {
    const m = p.match(/^(\w+)(?:!\w+)?\((.*)\)$/);
    if (m) {
      const rel = m[1];
      const fk = FK[rel];
      const ziel = (t[rel] ?? []).find((x) => x.id === r[fk]);
      o[rel] = ziel ? projiziere(t, rel, ziel, m[2]) : null;
    } else o[p] = r[p];
  }
  return o;
}
let neuNr = 0;
function attrappe(t, { fehler = {} } = {}) {
  const log = [];
  const schreiben = (st) => {
    const { table } = st;
    t[table] ??= [];
    if (st.op === "insert" || st.op === "upsert") {
      const zeilen = st.werte.map((w) => ({ ...w, id: w.id ?? `neu-${++neuNr}` }));
      t[table].push(...zeilen);
      log.push(`${st.op} ${table} ${zeilen.length}`);
      const kopie = zeilen.map((r) => ({ ...r }));
      return { data: st.zurueck ? (st.single ? kopie[0] : kopie) : null, count: null, error: null };
    }
    const treffer = t[table].filter((r) => st.filter.every((f) => f(r)));
    if (st.op === "update") {
      for (const r of treffer) Object.assign(r, st.werte);
      log.push(`update ${table} ${treffer.length} ${JSON.stringify(st.werte)}`);
      return { data: st.zurueck ? treffer.map((r) => ({ id: r.id })) : null, count: null, error: null };
    }
    for (const r of treffer) loesche(t, table, r.id);
    log.push(`delete ${table} ${treffer.length}`);
    return { data: st.zurueck ? treffer.map((r) => ({ id: r.id })) : null, count: st.count ? treffer.length : null, error: null };
  };
  return {
    log,
    rpc: async () => ({ data: false, error: null }),
    from(table) {
      const st = { table, op: "select", cols: "*", filter: [], order: [], range: null, count: false, head: false };
      const ausfuehren = () => {
        if (st.op !== "select") return schreiben(st);
        if (fehler[table]) return { data: null, count: null, error: { message: fehler[table], code: "57014" } };
        let rows = (t[table] ?? []).filter((r) => st.filter.every((f) => f(r)));
        if (st.head) return { data: null, count: st.count ? rows.length : null, error: null };
        if (st.order.length)
          rows = [...rows].sort((a, b) => {
            for (const k of st.order) if (a[k] !== b[k]) return a[k] == null ? -1 : b[k] == null ? 1 : a[k] < b[k] ? -1 : 1;
            return 0;
          });
        const [von, bis] = st.range ?? [0, PAGE - 1];
        if (st.range && von > 0 && von >= rows.length)
          return { data: null, count: null, error: { message: "Requested range not satisfiable", code: "PGRST103" } };
        rows = rows.slice(von, Math.min(bis + 1, von + PAGE));
        const data = rows.map((r) => projiziere(t, table, r, st.cols));
        if (st.single) return { data: data[0] ?? null, count: null, error: null };
        return { data, count: st.count ? data.length : null, error: null };
      };
      const api = {
        select(cols, opts) {
          if (st.op !== "select") { st.zurueck = true; return api; }
          st.cols = cols ?? "*"; st.count = !!opts?.count; st.head = !!opts?.head; return api;
        },
        delete(opts) { st.op = "delete"; st.count = !!opts?.count; return api; },
        update(w) { st.op = "update"; st.werte = w; return api; },
        insert(w) { st.op = "insert"; st.werte = Array.isArray(w) ? w : [w]; return api; },
        upsert(w) { st.op = "upsert"; st.werte = Array.isArray(w) ? w : [w]; return api; },
        maybeSingle() { st.single = true; return api; },
        single() { st.single = true; return api; },
        limit(n) { st.range = [0, n - 1]; return api; },
        gte(k, v) { st.filter.push((r) => r[k] >= v); return api; },
        lte(k, v) { st.filter.push((r) => r[k] <= v); return api; },
        gt(k, v) { st.filter.push((r) => r[k] != null && r[k] > v); return api; },
        in(k, vals) { const s = new Set(vals); st.filter.push((r) => s.has(r[k])); return api; },
        eq(k, v) { st.filter.push((r) => r[k] === v); return api; },
        neq(k, v) { st.filter.push((r) => r[k] != null && r[k] !== v); return api; },
        is(k, v) { st.filter.push((r) => (v === null ? r[k] == null : r[k] === v)); return api; },
        not(k, op, v) {
          if (op === "is" && v === null) st.filter.push((r) => r[k] != null);
          else if (op === "in") { const s = new Set(String(v).replace(/[()]/g, "").split(",")); st.filter.push((r) => !s.has(String(r[k]))); }
          return api;
        },
        or(ausdruck) {
          const tt = ausdruck.split(",").map((x) => x.split("."));
          st.filter.push((r) => tt.some(([k, op, v]) => (op === "is" && v === "null" ? r[k] == null : op === "eq" && String(r[k]) === v)));
          return api;
        },
        order(k) { st.order.push(k); return api; },
        range(a, b) { st.range = [a, b]; return api; },
        then(ok, nein) { return Promise.resolve(ausfuehren()).then(ok, nein); },
      };
      return api;
    },
  };
}

// ---------- Daten ----------
// Zwei Wochentags-Pläne, Start Mo 21.12.2026 (heute 27.12. = Woche 1), 3 Wochen.
// Woche 2 Mo (28.12.) hat Einheit 1 und 2. A (Anna) hat NUR in Einheit 2 eine
// Dauer eingetragen (alter Eintrag in einer anderen Einheit); B (Ben) nichts.
// Woche 3 Mo: frei. Tagesnotiz und Vorlage an jedem Tag gesetzt, damit sichtbar
// ist, ob sie überschrieben werden.
function welt(fn = () => {}) {
  const t = {
    training_plans: [], training_days: [], training_exercises: [], training_logs: [], training_notes: [],
    training_sessions: [], warmup_completions: [], exercise_selections: [], training_exercise_alternatives: [],
    estimated_1rm: [], exercise_settings: [],
    exercises: [{ id: "X", category: "strength", is_isometric: false }, { id: "Y", category: "strength", is_isometric: false }, { id: "Q", category: "strength", is_isometric: false }],
    profiles: [{ id: "A", name: "Anna", team_id: "team" }, { id: "B", name: "Ben", team_id: "team" }],
    templates: [{ id: "tpl", kind: "day" }, { id: "wtpl", kind: "week" }, { id: "wu", kind: "warmup" }],
    template_days: [
      { id: "td1", template_id: "tpl", week: 1, weekday: 1, unit_no: 1 },
      { id: "td2", template_id: "tpl", week: 1, weekday: 1, unit_no: 2 },
      { id: "wtd1", template_id: "wtpl", week: 1, weekday: 1, unit_no: 1 },
      { id: "wtd2", template_id: "wtpl", week: 1, weekday: 2, unit_no: 1 },
    ],
    template_exercises: [
      { id: "te1", template_day_id: "td1", exercise_id: "Q", sort_order: 0, sets: 3, is_warmup: false },
      { id: "te2", template_day_id: "td2", exercise_id: "Q", sort_order: 0, sets: 3, is_warmup: false },
      { id: "wte1", template_day_id: "wtd1", exercise_id: "Q", sort_order: 0, sets: 3, is_warmup: false },
      { id: "wte2", template_day_id: "wtd2", exercise_id: "Q", sort_order: 0, sets: 3, is_warmup: false },
    ],
    template_exercise_alternatives: [],
    training_blocks: [], match_days: [],
  };
  for (const [p, sp] of [["PA", "A"], ["PB", "B"]]) {
    t.training_plans.push({ id: p, player_id: sp, title: p, start_date: "2026-12-21", weeks_count: 3, mode: "weekday", rolling: false, created_at: "2026-12-01", archived_at: null, block_id: null });
    const tage = [
      ["1-1", 1, 1, 1, "2026-12-21"], ["2-1", 2, 1, 1, "2026-12-28"], ["2-1u2", 2, 1, 2, "2026-12-28"], ["3-1", 3, 1, 1, "2027-01-04"],
    ];
    for (const [k, week, weekday, unit, date] of tage) {
      const d = `${p}-${k}`;
      t.training_days.push({ id: d, plan_id: p, week, weekday, unit_no: unit, date, note: `Notiz ${d}`, template_id: `vorlage-${d}`, unit_label: null });
      t.training_exercises.push({ id: `${d}-e`, day_id: d, exercise_id: "X", sort_order: 0, is_warmup: false, sets: 3 });
    }
  }
  t.training_sessions.push({ id: "sA", player_id: "A", day_id: "PA-2-1u2", duration_min: 40, session_rpe: null, log_date: "2026-12-28" });
  fn(t);
  return t;
}
const schnapp = (t, plan) => ({
  tage: t.training_days.filter((d) => d.plan_id === plan).map((d) => `${d.id}[${d.note ?? "-"}|${d.template_id ?? "-"}]:${t.training_exercises.filter((e) => e.day_id === d.id).map((e) => e.exercise_id).join("")}`).sort(),
  einheiten: t.training_sessions.filter((s) => s.player_id === plan.slice(1)).length,
  wochen: t.training_plans.find((p) => p.id === plan)?.weeks_count,
});
const lauf = async (name, t, fn, opts) => {
  db = attrappe(t, opts);
  let r;
  try { r = await fn(); } catch (e) { r = { geworfen: String(e?.message ?? e) }; }
  console.log(`\n### ${name}\nAntwort: ${JSON.stringify(r)}\nGeschrieben: ${JSON.stringify(db.log)}`);
  console.log(`A: ${JSON.stringify(schnapp(t, "PA"))}`);
  console.log(`B: ${JSON.stringify(schnapp(t, "PB"))}`);
  return r;
};

const plans = require(join(root, "src/app/admin/plans/actions.ts"));
const templates = require(join(root, "src/app/admin/templates/actions.ts"));
const exercises = require(join(root, "src/app/admin/exercises/actions.ts"));
const live = require(join(root, "src/app/admin/live/actions.ts"));
const weekActions = require(join(root, "src/app/admin/blocks/week-actions.ts"));

const nur = process.argv[2];
const soll = (n) => !nur || n.includes(nur);

if (soll("faelle13")) {
  // Die 13 Fälle des Storage-Berichts (probe-0157), je ein Tag, durch die
  // echte Regel (tagesBelegung über selectIn mit neq-Filter).
  const { tagesBelegung } = require(join(root, "src/lib/blocks/belegung.ts"));
  const t = {
    training_exercises: [], training_logs: [], training_notes: [], training_sessions: [], warmup_completions: [], exercise_selections: [],
  };
  const ueb = (d, warm = false) => { const id = `${d}-e${warm ? "w" : ""}`; t.training_exercises.push({ id, day_id: d, is_warmup: warm }); return id; };
  const faelle = {
    saetze: (d) => t.training_logs.push({ id: `${d}-l`, training_exercise_id: ueb(d) }),
    warmup_saetze: (d) => { ueb(d); t.training_logs.push({ id: `${d}-l`, training_exercise_id: ueb(d, true) }); },
    dauer: (d) => { ueb(d); t.training_sessions.push({ id: `${d}-s`, day_id: d, duration_min: 30, session_rpe: null }); },
    null_min_ohne_anstrengung: (d) => { ueb(d); t.training_sessions.push({ id: `${d}-s`, day_id: d, duration_min: 0, session_rpe: null }); },
    einheit_null_null: (d) => { ueb(d); t.training_sessions.push({ id: `${d}-s`, day_id: d, duration_min: null, session_rpe: null }); },
    notiz: (d) => t.training_notes.push({ id: `${d}-n`, training_exercise_id: ueb(d), note: "x" }),
    leere_notiz: (d) => t.training_notes.push({ id: `${d}-n`, training_exercise_id: ueb(d), note: "" }),
    warmup_haken: (d) => { ueb(d); t.warmup_completions.push({ id: `${d}-w`, day_id: d, done: true }); },
    nur_anstrengung: (d) => { ueb(d); t.training_sessions.push({ id: `${d}-s`, day_id: d, duration_min: null, session_rpe: 6 }); },
    nichts: (d) => { ueb(d); },
    uebungswahl_allein: (d) => t.exercise_selections.push({ id: `${d}-x`, training_exercise_id: ueb(d), exercise_id: "Y" }),
    einheit_ohne_uebungen: (d) => t.training_sessions.push({ id: `${d}-s`, day_id: d, duration_min: 30, session_rpe: null }),
    tag_ohne_uebungen_ohne_einheit: () => {},
  };
  const SQL = { saetze: true, warmup_saetze: true, dauer: true, null_min_ohne_anstrengung: false, einheit_null_null: false, notiz: true, leere_notiz: false, warmup_haken: false, nur_anstrengung: true, nichts: false, uebungswahl_allein: false, einheit_ohne_uebungen: true, tag_ohne_uebungen_ohne_einheit: false };
  for (const [k, f] of Object.entries(faelle)) f(k);
  db = attrappe(t);
  const { erfasst } = await tagesBelegung(db, Object.keys(faelle));
  let gleich = 0;
  for (const k of Object.keys(faelle)) {
    const ts_ = erfasst.has(k);
    if (ts_ === SQL[k]) gleich++;
    console.log(`${k}: TS ${ts_ ? "t" : "f"}, 0157 laut Storage ${SQL[k] ? "t" : "f"}${ts_ === SQL[k] ? "" : "  !!! ABWEICHUNG"}`);
  }
  console.log(`gleich: ${gleich} von ${Object.keys(faelle).length}`);
}
if (soll("archive")) {
  const t = welt();
  await lauf("archivePlans [PA, PB]", t, () => plans.archivePlans(["PA", "PB"]));
  await lauf("restorePlans danach (swap=false)", t, () => plans.restorePlans(["PA", "PB"], false));
}
if (soll("deletePlans")) await lauf("deletePlans [PA, PB]", welt(), () => plans.deletePlans(["PA", "PB"]));
if (soll("clearDayForRoster")) await lauf("clearDayForRoster [A, B] 28.12.", welt(), () => plans.clearDayForRoster(["A", "B"], "2026-12-28"));
if (soll("applyDayTemplateForRoster")) await lauf("applyDayTemplateForRoster [A, B] 28.12. tpl (2 Einheiten)", welt(), () => plans.applyDayTemplateForRoster(["A", "B"], "2026-12-28", "tpl"));
if (soll("copyWeekForRoster")) await lauf("copyWeekForRoster [A, B] Woche 1 → 2, Mo", welt(), () => plans.copyWeekForRoster(["A", "B"], 1, 2, [1]));
if (soll("copyWeekToFollowing")) await lauf("copyWeekToFollowing PA ab Woche 1 (3 Wochen)", welt(), () => plans.copyWeekToFollowing("PA", 1, 3));
if (soll("loadDayTemplate")) {
  await lauf("loadDayTemplate tpl → PA Woche 2 Mo (gesperrt über Einheit 2)", welt(), () => templates.loadDayTemplate("tpl", "PA", 2, 1));
  await lauf("loadDayTemplate tpl → PB Woche 2 Mo (frei)", welt(), () => templates.loadDayTemplate("tpl", "PB", 2, 1));
}
if (soll("loadWeekTemplate")) await lauf("loadWeekTemplate wtpl → PA Woche 2", welt(), () => templates.loadWeekTemplate("wtpl", "PA", 2));
if (soll("applyTemplateToAthletes")) await lauf("applyTemplateToAthletes tpl day [A, B] Woche 2 Mo", welt(), () => templates.applyTemplateToAthletes("tpl", "day", ["A", "B"], 2, 1));
if (soll("deleteExercise")) {
  // X: Plan-Übung mit Satz bei A → abgelehnt.
  await lauf("deleteExercise X (Satz an Plan-Übung X)", welt((t) => t.training_logs.push({ id: "l1", player_id: "A", training_exercise_id: "PA-1-1-e", set_nr: 1, weight: 100, reps: 5, log_date: "2026-12-21" })), () => exercises.deleteExercise("X"));
  // Y: nur als Alternative gemacht (Wahl + Maximalwert), Sätze hängen an Plan-Übung X.
  const t = welt((t) => {
    t.training_exercise_alternatives.push({ id: "alt1", training_exercise_id: "PA-1-1-e", exercise_id: "Y" });
    t.exercise_selections.push({ id: "sel1", player_id: "A", training_exercise_id: "PA-1-1-e", exercise_id: "Y" });
    t.training_logs.push({ id: "l1", player_id: "A", training_exercise_id: "PA-1-1-e", set_nr: 1, weight: 100, reps: 5, log_date: "2026-12-21" });
    t.estimated_1rm.push({ id: "m1", player_id: "A", exercise_id: "Y", log_date: "2026-12-21", e1rm_value: 116.7 });
  });
  await lauf("deleteExercise Y (als Alternative gemacht: Wahl + Maximalwert unter Y)", t, () => exercises.deleteExercise("Y"));
  console.log(`danach: Sätze ${t.training_logs.length}, Wahl ${t.exercise_selections.length}, Maximalwerte ${t.estimated_1rm.length}`);
}
if (soll("copyBlockWeek")) {
  const t = welt((t) => {
    t.training_blocks.push({ id: "blk", team_id: "team", start_date: "2026-12-21", weeks_count: 3 });
    for (const p of t.training_plans) p.block_id = "blk";
  });
  await lauf("copyBlockWeek blk Woche 1 → 2 (weekday)", t, () => weekActions.copyBlockWeek("blk", 1, 2, "weekday"));
}
if (soll("insertWarmup")) {
  const t = welt((t) => {
    t.template_days.push({ id: "wud", template_id: "wu", week: 1, weekday: 1, unit_no: 1 });
    t.template_exercises.push({ id: "wue", template_day_id: "wud", exercise_id: "Q", sort_order: 0, sets: 1, is_warmup: true });
    t.training_exercises.push({ id: "PA-3-1-w", day_id: "PA-3-1", exercise_id: "Y", sort_order: -1, is_warmup: true, sets: 1 });
    t.training_notes.push({ id: "nw", player_id: "A", training_exercise_id: "PA-3-1-w", note: "zu schwer", log_date: "2027-01-04" });
  });
  await lauf("insertWarmupIntoPlanDay wu → PA Woche 3 Mo (Notiz am Warm-up)", t, () => templates.insertWarmupIntoPlanDay("wu", "PA", 3, 1));
}
if (soll("loescheEintraege")) {
  // Zwei Slots am selben Tag mit derselben Übung X: Slot e (100x5) und Slot e2 (120x5).
  const mk = () => welt((t) => {
    t.training_exercises.push({ id: "PA-1-1-e2", day_id: "PA-1-1", exercise_id: "X", sort_order: 1, is_warmup: false, sets: 3 });
    t.training_logs.push({ id: "l1", player_id: "A", training_exercise_id: "PA-1-1-e", set_nr: 1, weight: 100, reps: 5, rpe: null, log_date: "2026-12-21" });
    t.training_logs.push({ id: "l2", player_id: "A", training_exercise_id: "PA-1-1-e2", set_nr: 1, weight: 120, reps: 5, rpe: null, log_date: "2026-12-21" });
    t.training_notes.push({ id: "n1", player_id: "A", training_exercise_id: "PA-1-1-e", note: "falsch", log_date: "2026-12-21" });
  });
  const { bestE1RM } = require(join(root, "src/lib/1rm.ts"));
  const w100 = bestE1RM([{ weight: 100, reps: 5, rpe: null }]);
  const w120 = bestE1RM([{ weight: 120, reps: 5, rpe: null }]);
  console.log(`\ne1RM 100x5 = ${w100}, 120x5 = ${w120}`);
  for (const [fall, gespeichert] of [["gespeichert 120 (Slot e2 zuletzt)", w120], ["gespeichert 100 (Slot e zuletzt)", w100]]) {
    const t = mk();
    t.estimated_1rm.push({ id: "m1", player_id: "A", exercise_id: "X", log_date: "2026-12-21", e1rm_value: Math.round(gespeichert * 10) / 10 });
    await lauf(`loescheEintraegeDerUebung PA-1-1-e, ${fall}`, t, () => live.loescheEintraegeDerUebung("PA-1-1-e"));
    console.log(`danach: Sätze ${JSON.stringify(t.training_logs.map((l) => l.id))}, Notizen ${t.training_notes.length}, Maximalwerte ${JSON.stringify(t.estimated_1rm.map((m) => [m.exercise_id, m.e1rm_value]))}`);
  }
  {
    darf = false;
    const t = mk();
    await lauf("loescheEintraegeDerUebung ohne Zugehörigkeit", t, () => live.loescheEintraegeDerUebung("PA-1-1-e"));
    console.log(`danach: Sätze ${t.training_logs.length}, Notizen ${t.training_notes.length}`);
    darf = true;
  }
  {
    // Rücknahme: das Schreiben des Maximalwerts scheitert (estimated_1rm insert).
    const t = mk();
    t.estimated_1rm.push({ id: "m1", player_id: "A", exercise_id: "X", log_date: "2026-12-21", e1rm_value: Math.round(w100 * 10) / 10 });
    db = attrappe(t);
    const orig = db.from.bind(db);
    let n = 0;
    db.from = (tab) => {
      const q = orig(tab);
      if (tab !== "estimated_1rm") return q;
      const ins = q.insert;
      q.insert = (w) => { n++; const r = ins(w); if (n === 1) return { then: (ok) => Promise.resolve({ data: null, error: { message: "kaputt" } }).then(ok) }; return r; };
      return q;
    };
    const r = await live.loescheEintraegeDerUebung("PA-1-1-e");
    console.log(`\n### Rücknahme bei gescheitertem Maximalwert\nAntwort: ${JSON.stringify(r)}\nGeschrieben: ${JSON.stringify(db.log)}`);
    console.log(`danach: Sätze ${JSON.stringify(t.training_logs.map((l) => l.id).sort())}, Notizen ${t.training_notes.length}, Maximalwerte ${JSON.stringify(t.estimated_1rm.map((m) => [m.exercise_id, m.e1rm_value]))}`);
  }
}
