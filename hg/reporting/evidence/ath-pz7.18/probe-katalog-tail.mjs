
// ============================================================
// PROBE critical 2A: katalogUebungErfasst, Grenzfälle aus dem Brief.
// Nur im Scratch. Kein Teil des Projekts.
// ============================================================
{
  const basis = () => ({
    training_exercises: [{ id: "pX", exercise_id: "X" }, { id: "pY", exercise_id: "Y" }],
    exercise_selections: [], training_logs: [], training_notes: [], estimated_1rm: [],
  });
  const K = async (fn, opt) => { const t = basis(); fn(t); return katalogUebungErfasst(attrappe(t, opt), "X"); };

  // 1. als Alternative gemacht (Wahl + Satz desselben Athleten an pY)
  console.log("P1 Alternative gemacht:", await K((t) => {
    t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" });
    t.training_logs.push({ id: "l", player_id: "A", training_exercise_id: "pY" });
  }));
  // 2. nur Maximalwert
  console.log("P2 nur Maximalwert:", await K((t) => t.estimated_1rm.push({ id: "m", player_id: "A", exercise_id: "X" })));
  // 3. Wahl ohne Satz
  console.log("P3 Wahl ohne Satz:", await K((t) => t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" })));
  // 4. Satz eines anderen Athleten am gewählten Slot
  console.log("P4 Satz eines anderen am gewählten Slot:", await K((t) => {
    t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" });
    t.training_logs.push({ id: "l", player_id: "B", training_exercise_id: "pY" });
  }));
  // 4b. Satz eines anderen Athleten an Plan-Übung X selbst
  console.log("P4b Satz eines anderen an pX:", await K((t) => t.training_logs.push({ id: "l", player_id: "B", training_exercise_id: "pX" })));

  // 5. Mehr als 1000 Zeilen: 1200 Plan-Übungen mit X, nur die letzte hat einen Satz.
  {
    const t = basis();
    t.training_exercises = Array.from({ length: 1200 }, (_, i) => ({ id: id("pX", i), exercise_id: "X" }));
    t.training_logs.push({ id: "l", player_id: "A", training_exercise_id: id("pX", 1199) });
    const sb = attrappe(t);
    const r = await katalogUebungErfasst(sb, "X");
    const seiten = sb.anfragen.filter((a) => a.table === "training_exercises" && !a.head).map((a) => a.range);
    const maxIn = Math.max(...sb.anfragen.filter((a) => a.table === "training_logs").map((a) => a.inGroesse));
    console.log("P5 1200 Plan-Übungen, Satz an der letzten:", r, "Seiten training_exercises:", JSON.stringify(seiten), "größte in()-Liste training_logs:", maxIn);
  }
  // 5b. 1200 Wahlen von X (1200 Athleten an je einem Slot pY-i), Satz nur beim letzten.
  {
    const t = basis();
    t.training_exercises = Array.from({ length: 1200 }, (_, i) => ({ id: id("pY", i), exercise_id: "Y" }));
    t.exercise_selections = Array.from({ length: 1200 }, (_, i) => ({ id: id("w", i), player_id: id("A", i), training_exercise_id: id("pY", i), exercise_id: "X" }));
    t.training_logs.push({ id: "l", player_id: id("A", 1199), training_exercise_id: id("pY", 1199) });
    console.log("P5b 1200 Wahlen, Satz nur beim letzten Wählenden:", await katalogUebungErfasst(attrappe(t), "X"));
  }
  // 5c. 1200 Sätze ANDERER Athleten an pY-0, Satz des Wählenden dahinter.
  {
    const t = basis();
    t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" });
    for (let i = 0; i < 1200; i++) t.training_logs.push({ id: id("lb", i), player_id: "B", training_exercise_id: "pY" });
    t.training_logs.push({ id: "la", player_id: "A", training_exercise_id: "pY" });
    console.log("P5c 1200 fremde Sätze vor dem eigenen:", await katalogUebungErfasst(attrappe(t), "X"));
  }

  // 6. Lesefehler in jeder Tabelle → wirft (deleteExercise löscht dann nicht).
  for (const tabelle of ["training_exercises", "exercise_selections", "estimated_1rm", "training_logs", "training_notes"]) {
    let e = null, r;
    try {
      r = await K((t) => {
        t.exercise_selections.push({ id: "w", player_id: "A", training_exercise_id: "pY", exercise_id: "X" });
      }, { fehler: { [tabelle]: "timeout" } });
    } catch (x) { e = x; }
    console.log(`P6 Lesefehler ${tabelle}:`, e ? `wirft (${e.message})` : `KEIN Wurf, Ergebnis ${r}`);
  }
  // 6b. Lesefehler auf Seite 2 der Plan-Übungen (fehlerBei nr 2).
  {
    const t = basis();
    t.training_exercises = Array.from({ length: 1200 }, (_, i) => ({ id: id("pX", i), exercise_id: "X" }));
    let e = null, r;
    try { r = await katalogUebungErfasst(attrappe(t, { fehlerBei: { table: "training_exercises", nr: 2 } }), "X"); } catch (x) { e = x; }
    console.log("P6b Lesefehler Seite 2 training_exercises:", e ? `wirft (${e.message})` : `KEIN Wurf, Ergebnis ${r}`);
  }
}
