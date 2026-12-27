const mitEintraegen = (db) => {
  db.training_logs.forEach((r, i) => (r.id = `log-${i}`));
  db.training_notes = [{ id: "n1", player_id: "p", training_exercise_id: "a", note: "x" }];
  // Ein anderer Athlet am selben Slot bleibt unberührt.
  db.training_logs.push({ id: "fremd", player_id: "q", training_exercise_id: "a", log_date: T, weight: 80, reps: 5, rpe: 8 });
  return db;
};
