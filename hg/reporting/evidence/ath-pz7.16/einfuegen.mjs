// Jede Schreibstelle (insert/upsert) in src/ auf die 18 Tabellen mit
// `default current_date`, mit der Datumsspalte: steht sie im Aufruf (Fenster
// von 40 Zeilen ab .from(...)) oder nicht? Nur ein Wegweiser fuer die
// Durchsicht von Hand, kein Beweis.
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

const root = process.argv[2];
const SPALTE = {
  cmj_tests: "test_date", daily_loads: "log_date", diagnostics: "test_date", estimated_1rm: "log_date",
  hrv_entries: "entry_date", injuries: "date_onset", injury_events: "event_date", injury_phases: "phase_date",
  pain_reports: "report_date", physio_availability_rules: "valid_from", physio_sessions: "session_date",
  rehab_plan_checks: "check_date", rehab_test_results: "test_date", submax_hr_tests: "test_date",
  training_logs: "log_date", training_notes: "log_date", training_sessions: "log_date", wellness_entries: "entry_date",
};
const dateien = readdirSync(join(root, "src"), { recursive: true })
  .filter((p) => typeof p === "string" && /\.(ts|tsx)$/.test(p));
for (const p of dateien) {
  const zeilen = readFileSync(join(root, "src", p), "utf8").split("\n");
  zeilen.forEach((z, i) => {
    for (const m of z.matchAll(/\.from\(\s*["'`](\w+)["'`]\s*\)/g)) {
      const t = m[1];
      if (!SPALTE[t]) continue;
      const fenster = zeilen.slice(i, i + 6).join("\n");
      const art = fenster.match(/\.(insert|upsert)\(/)?.[1];
      if (!art) continue;
      const weit = zeilen.slice(Math.max(0, i - 40), i + 40).join("\n");
      const hat = new RegExp(`\\b${SPALTE[t]}\\b`).test(weit);
      console.log(`${hat ? "Datum in der Naehe" : "OHNE Datum      "} | ${t}.${SPALTE[t]} | ${art} | src/${p}:${i + 1}`);
    }
  });
}
