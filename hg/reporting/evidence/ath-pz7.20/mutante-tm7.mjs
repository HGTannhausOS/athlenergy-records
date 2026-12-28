// Mutante fuer test-migrations.mjs Abschnitt 7 an den ECHTEN Dateien: Kopie von
// Skript, Migrationen und Fahrplan in den Scratch, im Ausloeser von 0162 der
// Berliner Ausdruck durch current_date ersetzt (Variante a) bzw. im Rumpf von
// 0163 durch (now() at time zone 'UTC')::date (Variante b). Dann laeuft die Kopie.
import { cpSync, existsSync, mkdirSync, readFileSync, symlinkSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-pz720";
const S = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-pz720/storage";
for (const [v, datei, alt, neu] of [
  ["a", "0162_beginn_je_uebung.sql", "new.gemeldet_am := (now() at time zone 'Europe/Berlin')::date;", "new.gemeldet_am := current_date;"],
  ["b", "0163_block_zeigt_beginn.sql", "and st.gemeldet_am = (now() at time zone 'Europe/Berlin')::date)", "and st.gemeldet_am = (now() at time zone 'UTC')::date)"],
  ["heil", null, null, null],
]) {
  const D = `${S}/tm7-${v}`;
  mkdirSync(`${D}/scripts`, { recursive: true });
  mkdirSync(`${D}/docs`, { recursive: true });
  cpSync(`${WT}/supabase/migrations`, `${D}/supabase/migrations`, { recursive: true });
  cpSync(`${WT}/scripts/test-migrations.mjs`, `${D}/scripts/test-migrations.mjs`);
  cpSync(`${WT}/docs/grosses-update.md`, `${D}/docs/grosses-update.md`);
  // Abschnitt 2 liest src/ (Aufrufer der Funktionen): als Verweis, nur gelesen.
  if (!existsSync(`${D}/src`)) symlinkSync(`${WT}/src`, `${D}/src`);
  if (datei) {
    const p = `${D}/supabase/migrations/${datei}`;
    const s = readFileSync(p, "utf8");
    if (s.split(alt).length !== 2) throw new Error(`Anker nicht genau einmal: ${v}`);
    writeFileSync(p, s.replace(alt, neu));
  }
  const r = spawnSync("node", [`${D}/scripts/test-migrations.mjs`], { encoding: "utf8" });
  console.log(`== Variante ${v}: exit ${r.status}`);
  console.log((r.stdout + r.stderr).split("\n").filter((z) => /FAIL|OK –|fehlgeschlagen|^  0/.test(z)).join("\n"));
}
