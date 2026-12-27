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
const mitEintraegen = (db) => {
  db.training_logs.forEach((r, i) => (r.id = `log-${i}`));
  db.training_notes = [{ id: "n1", player_id: "p", training_exercise_id: "a", note: "x" }];
  // Ein anderer Athlet am selben Slot bleibt unberührt.
  db.training_logs.push({ id: "fremd", player_id: "q", training_exercise_id: "a", log_date: T, weight: 80, reps: 5, rpe: 8 });
  return db;
};

// ============================================================
// PROBE critical 2A: loescheEintraegeMitUmzug – Stücke zu 150, Rücknahme
// nach gescheitertem zweiten Stück, Maximalwert bei einem Nachzügler.
// Nur im Scratch. Kein Teil des Projekts.
// ============================================================
const mitVielenSaetzen = (n) => {
  const db = lage({ a: ["LHB", 100] }, { LHB: 140 });
  // n Sätze am Slot a über n Tage (Einheiten-Plan), je eigener Kennung.
  db.training_logs = Array.from({ length: n }, (_, i) => ({
    id: `s${String(i).padStart(4, "0")}`, player_id: "p", training_exercise_id: "a",
    log_date: i === 0 ? T : `2026-${String(1 + (i % 9)).padStart(2, "0")}-${String(1 + (i % 27)).padStart(2, "0")}`,
    weight: 100, reps: 10, rpe: 8, set_nr: 1 + Math.floor(i / 243),
  }));
  db.training_notes = [{ id: "n1", player_id: "p", training_exercise_id: "a", log_date: T, note: "x" }];
  return db;
};

// A. 200 Sätze, alles klappt: Wie viele DELETE-Anfragen, mit welcher Größe?
{
  const db = mitVielenSaetzen(200);
  const echt = attrappe(db);
  const groessen = [];
  const zaehl = { from: (t) => { const q = echt.from(t); if (t === "training_logs") { const inn = q.in; q.in = (s, w) => { groessen.push(w.length); return inn(s, w); }; } return q; } };
  const r = await loescheEintraegeMitUmzug(zaehl, { playerId: "p", trainingExerciseId: "a" });
  console.log("A 200 Sätze:", JSON.stringify(r), "übrig", db.training_logs.length, "in()-Größen an training_logs:", JSON.stringify(groessen));
}

// B. 200 Sätze, das ZWEITE Stück scheitert: Rücknahme?
{
  const db = mitVielenSaetzen(200);
  let n = 0;
  const kaputt = (art, t) => art === "delete" && t === "training_logs" && ++n === 2;
  const echt = attrappe(db, kaputt);
  const rueck = [];
  const spion = { from: (t) => { const q = echt.from(t); if (t === "training_logs") { const inn = q.in; q.in = (s, w) => { rueck.push(w.length); return inn(s, w); }; } return q; } };
  let e = null;
  try { await loescheEintraegeMitUmzug(spion, { playerId: "p", trainingExerciseId: "a" }); } catch (x) { e = x; }
  console.log("B zweites Stück scheitert:", e ? `wirft „${e.message}“` : "kein Wurf", "| Sätze danach", db.training_logs.length, "von 200 | Notizen", db.training_notes.length,
    "| e1RM p/T", JSON.stringify(db.estimated_1rm.filter((w) => w.player_id === "p" && w.log_date === T)), "| in()-Größen an training_logs:", JSON.stringify(rueck));
}

// B2. Wie B, aber die Attrappe weist eine in()-Liste über 150 Werte ab, wie
// eine zu lange URL (die Grenze der echten Datenbank ist NICHT gemessen).
{
  const db = mitVielenSaetzen(200);
  let n = 0;
  const kaputt = (art, t) => art === "delete" && t === "training_logs" && ++n === 2;
  const echt = attrappe(db, kaputt);
  const urlGrenze = { from: (t) => { const q = echt.from(t); const inn = q.in; q.in = (s, w) => { if (w.length > 150) q.then = (ok) => Promise.resolve({ data: null, error: { message: "URI too long" } }).then(ok); return inn(s, w); }; return q; } };
  let e = null;
  try { await loescheEintraegeMitUmzug(urlGrenze, { playerId: "p", trainingExerciseId: "a" }); } catch (x) { e = x; }
  console.log("B2 zweites Stück scheitert, in() > 150 abgewiesen:", e ? `wirft „${e.message}“` : "kein Wurf", "| Sätze danach", db.training_logs.length, "von 200");
}

// C. Nachzügler am selben Tag: Maximalwert danach?
{
  const db = mitEintraegen(lage({ a: ["LHB", 100] }, { LHB: 140 }));
  const echt = attrappe(db);
  let gelesen = false;
  const mitNachzuegler = {
    from: (t) => {
      const q = echt.from(t);
      if (t !== "training_logs" || gelesen) return q;
      const then = q.then;
      q.then = (ok, nein) => then.call(q, (a) => {
        if (!gelesen && Array.isArray(a.data)) {
          gelesen = true;
          db.training_logs.push({ id: "nachzuegler", player_id: "p", training_exercise_id: "a", log_date: T, weight: 90, reps: 10, rpe: 8 });
          // coreSave schreibt den Maximalwert des Nachzüglers (90 × 1,4 = 126).
          db.estimated_1rm = db.estimated_1rm.filter((w) => !(w.player_id === "p" && w.log_date === T && w.exercise_id === "LHB"));
          db.estimated_1rm.push({ player_id: "p", log_date: T, exercise_id: "LHB", e1rm_value: 126 });
        }
        return ok(a);
      }, nein);
      return q;
    },
  };
  const r = await loescheEintraegeMitUmzug(mitNachzuegler, { playerId: "p", trainingExerciseId: "a" });
  console.log("C Nachzügler:", JSON.stringify(r), "| Sätze am Slot:", JSON.stringify(db.training_logs.filter((l) => l.training_exercise_id === "a").map((l) => l.id)),
    "| e1RM p/T LHB:", JSON.stringify(db.estimated_1rm.filter((w) => w.player_id === "p" && w.log_date === T && w.exercise_id === "LHB").map((w) => w.e1rm_value)));
}
