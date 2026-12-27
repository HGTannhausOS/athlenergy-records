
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
