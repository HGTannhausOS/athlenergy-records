// ============================================================
// UEBUNG NACH DEM EINTRAGEN GETAUSCHT: DER MAXIMALWERT ZIEHT MIT.
//
// ANLASS (v2.0.3, HG): Beinpresse einbeinig → beidbeinig nachtraeglich im Plan
// korrigiert. Die Saetze wanderten, die Maximalwerte blieben liegen.
//
// Geprueft wird der ganze Weg (Plan lesen, tauschen, Werte schreiben,
// zuruecknehmen) gegen eine Attrappe, die wirklich filtert und schreibt. Die
// Faelle A–D stammen vom pruefer (04.12.2026), der die erste Fassung damit
// widerlegt hat. Dazu: Niemand tauscht eine Plan-Uebung an diesem Weg vorbei.
// ============================================================

import { execSync } from "node:child_process";
import { mkdtempSync, readdirSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { createRequire } from "node:module";

const root = resolve(import.meta.dirname, "..");
const out = mkdtempSync(join(tmpdir(), "e1rmtausch-"));
execSync(
  `npx tsc --outDir "${out}" --rootDir "${join(root, "src/lib")}" --module commonjs --target es2020 --skipLibCheck "${join(root, "src/lib/training/e1rmNachTausch.ts")}"`,
  { stdio: "pipe", cwd: root }
);
const require = createRequire(import.meta.url);
const { zaehltFuerE1rm, tauschePlanUebung, waehleUebung, loescheEintraegeMitUmzug } = require(join(out, "training/e1rmNachTausch.js"));

let total = 0;
let fail = 0;
const check = (label, got, exp) => {
  total++;
  if (JSON.stringify(got) === JSON.stringify(exp)) return;
  fail++;
  console.error(`FAIL ${label}\n  erwartet ${JSON.stringify(exp)}  erhalten ${JSON.stringify(got)}`);
};

console.error = ((echt) => (...a) => (String(a[0]).startsWith("FAIL") ? echt(...a) : undefined))(console.error);

check("Kraft zaehlt", zaehltFuerE1rm({ category: "strength", is_isometric: false }), true);
check("fehlende Kategorie ist Kraft", zaehltFuerE1rm({ category: null, is_isometric: null }), true);
check("isometrisch zaehlt nicht", zaehltFuerE1rm({ category: "strength", is_isometric: true }), false);
check("Sprint zaehlt nicht", zaehltFuerE1rm({ category: "speed", is_isometric: false }), false);

// ---------- Attrappe ----------
// `kaputt(art, tabelle, zeile)` → true laesst den Schritt scheitern.
function attrappe(db, kaputt = () => false) {
  const mitPlan = (t, r) =>
    t === "training_logs" ? { ...r, training_exercises: { exercise_id: db.training_exercises.find((x) => x.id === r.training_exercise_id).exercise_id } }
    : t === "training_exercises" ? { ...r, training_days: { training_plans: { player_id: "p" } } } : { ...r };
  return {
    from(tabelle) {
      const f = [];
      let art = "select", neu = null, eine = false, zaehlen = false;
      const q = {
        select: () => q,
        maybeSingle: () => ((eine = true), q),
        delete: (o) => ((art = "delete"), (zaehlen = !!o?.count), q),
        update: (z) => ((art = "update"), (neu = z), q),
        insert: (z) => ((art = "insert"), (neu = z), q),
        upsert: (z) => ((art = "upsert"), (neu = z), q),
        eq: (s, w) => (f.push((r) => r[s] === w), q),
        in: (s, w) => (f.push((r) => w.includes(r[s])), q),
        then(ok, nein) {
          const passt = (r) => f.every((g) => g(r));
          const z = db[tabelle];
          let a = { data: null, error: null };
          if (kaputt(art, tabelle, neu)) a = { data: null, error: { message: "kaputt" } };
          else if (art === "insert") z.push(...(Array.isArray(neu) ? neu : [neu]).map((r) => ({ ...r })));
          else if (art === "upsert") {
            const da = z.find((r) => r.player_id === neu.player_id && r.training_exercise_id === neu.training_exercise_id);
            da ? Object.assign(da, neu) : z.push({ ...neu });
          } else if (art === "delete") {
            db[tabelle] = z.filter((r) => !passt(r));
            if (zaehlen) a.count = z.length - db[tabelle].length;
          }
          else if (art === "update") a.data = z.filter(passt).map((r) => Object.assign(r, neu));
          else a.data = eine ? (z.filter(passt).map((r) => mitPlan(tabelle, r))[0] ?? null) : z.filter(passt).map((r) => mitPlan(tabelle, r));
          return Promise.resolve(a).then(ok, nein);
        },
      };
      return q;
    },
  };
}

// ---------- Baukasten: eintraege = { te: [planUebung, kg, alternativen] } ----------
// 10 Wdh. @ RPE 8 = Gewicht × 1,4
const T = "2026-11-16";
const lage = (eintraege, werte, wahl = {}) => ({
  training_exercises: Object.entries(eintraege).map(([id, [exercise_id]]) => ({ id, exercise_id })),
  training_logs: Object.entries(eintraege).filter(([, e]) => e[1]).map(([id, e]) => ({ player_id: "p", training_exercise_id: id, log_date: T, weight: e[1], reps: 10, rpe: 8 })),
  training_exercise_alternatives: Object.entries(eintraege).flatMap(([id, e]) => (e[2] ?? []).map((exercise_id) => ({ training_exercise_id: id, exercise_id }))),
  exercise_selections: Object.entries(wahl).map(([id, exercise_id]) => ({ player_id: "p", training_exercise_id: id, exercise_id, created_at: "2026-11-01" })),
  exercises: ["LHB", "KH", "CP", "X"].map((id) => ({ id, category: "strength", is_isometric: false })).concat({ id: "ISO", category: "strength", is_isometric: true }),
  estimated_1rm: Object.entries(werte).map(([exercise_id, e1rm_value]) => ({ player_id: "p", log_date: T, exercise_id, e1rm_value }))
    .concat({ player_id: "q", log_date: T, exercise_id: "LHB", e1rm_value: 77 }, { player_id: "p", log_date: "2026-11-09", exercise_id: "LHB", e1rm_value: 66 }),
});
const werte = (db) => {
  check("andere Athleten und Tage unberuehrt", db.estimated_1rm.filter((r) => r.player_id === "q" || r.log_date !== T).map((r) => r.e1rm_value), [77, 66]);
  return Object.fromEntries(db.estimated_1rm.filter((r) => r.player_id === "p" && r.log_date === T).map((r) => [r.exercise_id, r.e1rm_value]).sort());
};
