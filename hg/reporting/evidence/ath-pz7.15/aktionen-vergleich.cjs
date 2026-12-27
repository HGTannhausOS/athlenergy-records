// Gegenprobe auf Aktionsebene: deleteBlock und clearCells aus HEAD und aus dem
// Worktree gegen dieselbe In-Memory-Datenbank (PostgREST-Grenze 1 000 Zeilen,
// Cascade plan -> tag -> uebung -> eintrag wie 0001_init.sql).
// Aufruf: node aktionen-vergleich.cjs <worktree> <actions.ts>
const path = require("node:path");
const Module = require("node:module");
const wt = path.resolve(process.argv[2]);
const ziel = path.resolve(process.argv[3]);
require(path.join(wt, "node_modules/sucrase/register"));

let DB = null;
const stubs = {
  "next/cache": { revalidatePath() {} },
  "@/lib/supabase/server": { createClient: () => client() },
  "@/lib/auth": { requireManagerWrite: async () => ({ id: "trainer", role: "admin" }) },
};
const origLoad = Module._load;
Module._load = function (req, ...rest) {
  if (stubs[req]) return stubs[req];
  return origLoad.call(this, req, ...rest);
};
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (r, ...rest) {
  if (r.startsWith("@/")) return origResolve.call(this, path.join(wt, "src", r.slice(2)), ...rest);
  return origResolve.call(this, r, ...rest);
};

const PAGE = 1000;
function client() {
  return {
    from(table) {
      const st = { op: "select", cols: "*", f: [], order: [], range: null, count: false, head: false, single: false, werte: null };
      const treffer = () => DB[table].filter((r) => st.f.every((g) => g(r)));
      const run = () => {
        if (st.op === "delete") {
          const weg = treffer();
          for (const r of weg) loesche(table, r.id);
          return { data: null, error: null, count: st.count ? weg.length : null };
        }
        if (st.op === "update") {
          for (const r of treffer()) Object.assign(r, st.werte);
          return { data: null, error: null };
        }
        if (process.env.FEHLER === table) return { data: null, error: { message: "statement timeout", code: "57014" }, count: null };
        let rows = treffer();
        if (st.head) return { data: null, error: null, count: rows.length };
        if (st.order.length) rows = [...rows].sort((a, b) => { for (const k of st.order) if (a[k] !== b[k]) return a[k] < b[k] ? -1 : 1; return 0; });
        const [von, bis] = st.range ?? [0, PAGE - 1];
        if (st.range && von > 0 && von >= rows.length) return { data: null, error: { message: "range" } };
        rows = rows.slice(von, Math.min(bis + 1, von + PAGE));
        if (st.single) return { data: rows[0] ?? null, error: null };
        return { data: rows.map((r) => ({ ...r })), error: null, count: null };
      };
      const api = {
        select(c, o) { if (st.op === "select") { st.cols = c; st.count = !!o?.count; st.head = !!o?.head; } return api; },
        delete(o) { st.op = "delete"; st.count = !!o?.count; return api; },
        update(w) { st.op = "update"; st.werte = w; return api; },
        eq(k, v) { st.f.push((r) => r[k] === v); return api; },
        in(k, v) { const s = new Set(v); st.f.push((r) => s.has(r[k])); return api; },
        not(k, _op, _v) { st.f.push((r) => r[k] != null); return api; },
        is(k, v) { st.f.push((r) => (r[k] ?? null) === v); return api; },
        order(k) { st.order.push(k); return api; },
        range(a, b) { st.range = [a, b]; return api; },
        maybeSingle() { st.single = true; return api; },
        then(ok, nein) { return Promise.resolve(run()).then(ok, nein); },
      };
      return api;
    },
  };
}
const KIND = { training_plans: [["training_days", "plan_id"]], training_days: [["training_exercises", "day_id"]], training_exercises: [["training_logs", "training_exercise_id"]], training_blocks: [], training_logs: [] };
function loesche(table, id) {
  for (const [k, spalte] of KIND[table]) for (const r of DB[k].filter((x) => x[spalte] === id)) loesche(k, r.id);
  DB[table] = DB[table].filter((r) => r.id !== id);
}

const id = (p, n) => `${p}-${String(n).padStart(5, "0")}`;
function aufbauen() {
  DB = { training_blocks: [{ id: "blk" }], training_plans: [], training_days: [], training_exercises: [], training_logs: [] };
  for (let p = 0; p < 30; p++) DB.training_plans.push({ id: id("plan", p), player_id: id("ath", p), archived_at: null, weeks_count: 9, block_id: "blk" });
  for (let p = 0; p < 30; p++) for (let t = 0; t < 60; t++) DB.training_days.push({ id: id("tag", p * 60 + t), plan_id: id("plan", p), date: `2027-01-${String((t % 28) + 1).padStart(2, "0")}`, unit_no: 1 + Math.floor(t / 28) });
  for (const [i, d] of DB.training_days.entries()) for (let u = 0; u < 8; u++) DB.training_exercises.push({ id: id("ueb", i * 8 + u), day_id: d.id });
  // 1 200 Eintraege auf den ersten Tagen von Plan 0, dann 32 auf dem letzten Tag von Plan 29.
  for (let u = 0; u < 300; u++) for (let s = 1; s <= 4; s++) DB.training_logs.push({ id: id("log", DB.training_logs.length), training_exercise_id: id("ueb", u) });
  const letzter = DB.training_days[DB.training_days.length - 1];
  for (const e of DB.training_exercises.filter((x) => x.day_id === letzter.id)) for (let s = 1; s <= 4; s++) DB.training_logs.push({ id: id("log", DB.training_logs.length), training_exercise_id: e.id });
  return letzter;
}
const logsVonPlan = (planId) => {
  const tage = new Set(DB.training_days.filter((d) => d.plan_id === planId).map((d) => d.id));
  const ueb = new Set(DB.training_exercises.filter((e) => tage.has(e.day_id)).map((e) => e.id));
  return DB.training_logs.filter((l) => ueb.has(l.training_exercise_id)).length;
};

(async () => {
  const mod = require(ziel);
  console.log(`== ${path.basename(ziel)}`);

  aufbauen();
  const vorher = DB.training_logs.length;
  const r1 = await mod.deleteBlock("blk", true);
  console.log(`deleteBlock: ${JSON.stringify(r1)}`);
  console.log(`  Eintraege vorher ${vorher}, nachher ${DB.training_logs.length}; Plan 29 noch da: ${DB.training_plans.some((p) => p.id === id("plan", 29))}, seine Eintraege: ${logsVonPlan(id("plan", 29))}`);

  const letzter = aufbauen();
  // Zellen: alle Tage von Plan 0 und Plan 29, die erste Woche jeder Einheit (date+unit_no).
  const zellen = DB.training_days.filter((d) => d.plan_id === id("plan", 0) || d.plan_id === id("plan", 29)).map((d) => ({ playerId: DB.training_plans.find((p) => p.id === d.plan_id).player_id, date: d.date, unitNo: d.unit_no }));
  const vorher2 = DB.training_logs.length;
  const r2 = await mod.clearCells("blk", zellen);
  console.log(`clearCells (${zellen.length} Zellen): ${JSON.stringify(r2)}`);
  console.log(`  Eintraege vorher ${vorher2}, nachher ${DB.training_logs.length}; letzter Tag hat noch Uebungen: ${DB.training_exercises.filter((e) => e.day_id === letzter.id).length}`);
})().catch((e) => { console.error("ABBRUCH", e); process.exit(2); });
