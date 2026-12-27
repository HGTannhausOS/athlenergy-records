// critical ath-4r3 Runde 2: Kopien des Fahrplans fuer die Gegenprobe von
// Abschnitt 4 (scripts/test-migrations.mjs). Schreibt nur in diesen Ordner.
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const src = process.argv[2];
const out = import.meta.dirname;
const text = readFileSync(src, "utf8");

const varianten = {
  // R0: heil
  R0: text,
  // R1: Einspielschritt 0153-B ohne Dateinamen (Haken bleibt als Text, Name weg).
  // Der Dateiname steht dann nur noch im Fliesstext von 0153-A.
  R1: text.replace(
    "- [ ] Inhalt von `supabase/migrations/0153_leserechte_messwerte.sql`\n      komplett in den SQL-Editor, ausführen.",
    "- [ ] Inhalt komplett in den SQL-Editor, ausführen."
  ),
  // R2: wie R1, zusaetzlich der Satz in 0153-A ohne Dateinamen -> muss rot werden.
  R2: text
    .replace(
      "- [ ] Inhalt von `supabase/migrations/0153_leserechte_messwerte.sql`\n      komplett in den SQL-Editor, ausführen.",
      "- [ ] Inhalt komplett in den SQL-Editor, ausführen."
    )
    .replace("`supabase/migrations/0153_leserechte_messwerte.sql`; hier", "der Migration; hier"),
};

for (const [name, t] of Object.entries(varianten)) {
  if (name !== "R0" && t === text) throw new Error(`${name}: Ersetzung griff nicht`);
  const n = (t.match(/supabase\/migrations\/0153_leserechte_messwerte\.sql/g) ?? []).length;
  writeFileSync(join(out, `fahrplan-${name}.md`), t);
  console.log(`${name}: Nennungen 0153-Dateiname = ${n}`);
}
