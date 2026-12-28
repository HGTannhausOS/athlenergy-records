// Runde 2b (critical ath-yjo.1, F3): Die Formen aus r2, die an archiveBlock
// nur über den Selbsttest („archiveBlock-Ersetzung greift“) rot wurden, an
// einer Aktion OHNE Selbsttest-Kopplung (setDayNote, setBlockWeeks,
// loadDayTemplate). Gelesen wird „keine Aktion ohne Mannschaftsprüfung“.
// Aufruf: node mutiere-aufrufe-r2b.mjs
import { readFileSync, writeFileSync, existsSync, mkdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join, dirname } from "node:path";

const K = join(import.meta.dirname, "kopie");
const BL = "src/app/admin/blocks/actions.ts";
const PL = "src/app/admin/plans/actions.ts";
const TP = "src/app/admin/templates/actions.ts";

const ND_ALT = "  const me = await requireManagerWrite();\n  const zugang = await pruefePlanZugang(me, { plaene: [planId] });\n  if (!zugang.ok) return zugang;\n  return schreibAktion(\n    \"setDayNote\"";
const ND_DAVOR = (zeile) => "  const me = await requireManagerWrite();\n" + zeile + "  const zugang = await pruefePlanZugang(me, { plaene: [planId] });\n  if (!zugang.ok) return zugang;\n  return schreibAktion(\n    \"setDayNote\"";
const IMPORT = "import { mondayOfWeek } from \"@/lib/week\";";
const C_TS = 'import { createClient } from "@/lib/supabase/server";\nexport async function zzC(id: string) {\n  await createClient().from("training_plans").delete().eq("id", id);\n}\n';

const M = [
  ["A2b Auswertung ohne return (setBlockWeeks)", [[BL,
    "  if (!zugang.ok) return zugang;\n  const ausgelassen = ausgelassenSatz(zugang.ausgelasseneMitglieder);\n  const b = raw as {\n    start_date: string;\n    weeks_count: number;\n    weekdays: number[] | null;\n  } | null;\n  if (!b) return { ok: false, message: \"Block nicht gefunden.\" };\n  if (weeks === b.weeks_count)",
    "  if (!zugang.ok) { /* nichts */ }\n  const ausgelassen = ausgelassenSatz(zugang.ok ? zugang.ausgelasseneMitglieder : 0);\n  const b = raw as {\n    start_date: string;\n    weeks_count: number;\n    weekdays: number[] | null;\n  } | null;\n  if (!b) return { ok: false, message: \"Block nicht gefunden.\" };\n  if (weeks === b.weeks_count)"]]],
  ["A5b Schreiben ueber Pfeil-Helfer vor der Pruefung (setDayNote)", [[PL, ND_ALT,
    ND_DAVOR("  await wegDamit(planId);\n")],
    [PL, "export async function setDayNote(", "const wegDamit = async (id: string) => { await createClient().from(\"training_days\").delete().eq(\"plan_id\", id); };\nexport async function setDayNote("]]],
  ["G2 guarded: Auswertung im Zweig des Rueckrufs (loadDayTemplate)", [[TP,
    "  if (!zugang.ok) return zugang;\n  // ath-pz7.18: Ein Lesefehler hieß „Template ist leer“.\n  if (tplErr) return { ok: false, message: `Nicht geladen. Vorlage lesen fehlgeschlagen: ${tplErr.message}` };\n  const units",
    "  if (week > 99) {\n    if (!zugang.ok) return zugang;\n  }\n  // ath-pz7.18: Ein Lesefehler hieß „Template ist leer“.\n  if (tplErr) return { ok: false, message: `Nicht geladen. Vorlage lesen fehlgeschlagen: ${tplErr.message}` };\n  const units"]]],
  ["V1 Ergebnis ueberschrieben (setDayNote)", [[PL, ND_ALT,
    "  const me = await requireManagerWrite();\n  let zugang = await pruefePlanZugang(me, { plaene: [planId] });\n  if (planId) zugang = { ok: true, ausgelasseneMitglieder: 0, ausgelassenePlaene: 0 };\n  if (!zugang.ok) return zugang;\n  return schreibAktion(\n    \"setDayNote\""]]],
  ["V2 Default-Import eines Schreibers vor der Pruefung (setDayNote)", [[PL, ND_ALT, ND_DAVOR("  await zzWeg(planId);\n")],
    [PL, IMPORT, IMPORT + "\nimport zzWeg from \"@/lib/zz/b\";"]],
    { "src/lib/zz/b.ts": 'import { createClient } from "@/lib/supabase/server";\nexport default async function weg(id: string) {\n  await createClient().from("training_plans").delete().eq("id", id);\n}\n' }],
  ["V3 Schreiben ueber zwei Importebenen vor der Pruefung (setDayNote)", [[PL, ND_ALT, ND_DAVOR("  await zzA(planId);\n")],
    [PL, IMPORT, IMPORT + "\nimport { zzA } from \"@/lib/zz/a\";"]],
    { "src/lib/zz/a.ts": 'import { zzC } from "./c";\nexport async function zzA(id: string) {\n  await zzC(id);\n}\n', "src/lib/zz/c.ts": C_TS }],
  ["V4 Namensraum-Import eines Schreibers vor der Pruefung (setDayNote)", [[PL, ND_ALT, ND_DAVOR("  await zzNs.zzC(planId);\n")],
    [PL, IMPORT, IMPORT + "\nimport * as zzNs from \"@/lib/zz/c\";"]],
    { "src/lib/zz/c.ts": C_TS }],
  ["V5 Kontrolle: benannter Import eines Schreibers (eine Ebene) vor der Pruefung (setDayNote)", [[PL, ND_ALT, ND_DAVOR("  await zzC(planId);\n")],
    [PL, IMPORT, IMPORT + "\nimport { zzC } from \"@/lib/zz/c\";"]],
    { "src/lib/zz/c.ts": C_TS }],
];

for (const [name, aenderungen, neueDateien = {}] of M) {
  const orig = new Map();
  const aktuell = new Map();
  let greift = true;
  for (const [rel, alt, neu] of aenderungen) {
    const datei = join(K, rel);
    if (!orig.has(datei)) { orig.set(datei, readFileSync(datei, "utf8")); aktuell.set(datei, orig.get(datei)); }
    const text = aktuell.get(datei);
    const n = text.split(alt).length - 1;
    if (n !== 1) { console.log(`## ${name}: ERSETZUNG GREIFT ${n}-mal (${rel})`); greift = false; break; }
    aktuell.set(datei, text.replace(alt, neu));
  }
  if (!greift) continue;
  for (const [d, t] of aktuell) writeFileSync(d, t);
  const angelegt = [];
  for (const [rel, inhalt] of Object.entries(neueDateien)) {
    const d = join(K, rel);
    if (existsSync(d) && readFileSync(d, "utf8") !== "") throw new Error(`${rel} gibt es schon`);
    mkdirSync(dirname(d), { recursive: true });
    writeFileSync(d, inhalt);
    angelegt.push(d);
  }
  const r = spawnSync("node", [join(K, "scripts/test-plan-zugang-aufrufe.mjs")], { cwd: K, encoding: "utf8" });
  for (const [d, t] of orig) writeFileSync(d, t);
  for (const d of angelegt) writeFileSync(d, "");
  const z = (r.stdout + r.stderr).split("\n").filter((x) => /^FAIL|fehlgeschlagen|^OK|Offen|^  src/.test(x)).slice(0, 8);
  console.log(`## ${name} → exit ${r.status}\n   ${z.join("\n   ")}`);
}
