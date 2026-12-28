// Runde 2 (critical ath-yjo.1, F3): Mutanten A2–A5 aus Runde 1 erneut, dazu
// Umgehungsversuche über die Ausnahmen `{ zweig }` und `guarded` und weitere
// Formen. Je Mutante: Kopie ändern, test-plan-zugang-aufrufe.mjs der KOPIE
// laufen lassen, Datei zurückschreiben. Eins nach dem anderen.
// Aufruf: node mutiere-aufrufe-r2.mjs
import { readFileSync, writeFileSync, existsSync, mkdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join, dirname } from "node:path";

const K = join(import.meta.dirname, "kopie");
const BL = "src/app/admin/blocks/actions.ts";
const PL = "src/app/admin/plans/actions.ts";
const TR = "src/app/training/actions.ts";
const TP = "src/app/admin/templates/actions.ts";

const ARCH_ALT = "  const me = await requireManagerWrite();\n  const zugang = await pruefePlanZugang(me, { bloecke: [blockId] });\n  if (!zugang.ok) return zugang;\n  const supabase = createClient();\n  const { error } = await supabase\n    .from(\"training_blocks\")";
const ARCH_KOPF = "export async function archiveBlock(blockId: string): Promise<BlockResult> {\n";

// [Name, [[Datei, alt, neu], …], neue Dateien {pfad: inhalt}?]
const M = [
  ["A2 Auswertung ohne return (archiveBlock)", [[BL, ARCH_ALT,
    "  const me = await requireManagerWrite();\n  const zugang = await pruefePlanZugang(me, { bloecke: [blockId] });\n  if (!zugang.ok) console.log(\"egal\");\n  const supabase = createClient();\n  const { error } = await supabase\n    .from(\"training_blocks\")"]]],
  ["A2b Auswertung ohne return, Block leer (setBlockWeekdays)", [[BL,
    "  if (!zugang.ok) return zugang;\n  const ausgelassen = ausgelassenSatz(zugang.ausgelasseneMitglieder);\n  const b = raw as {",
    "  if (!zugang.ok) { /* nichts */ }\n  const ausgelassen = ausgelassenSatz(zugang.ok ? zugang.ausgelasseneMitglieder : 0);\n  const b = raw as {"]]],
  ["A3 neue Aktion als export const ohne Pruefung", [[PL, "export async function createPlan(",
    'export const loescheAllesFremde = async (planId: string) => {\n  await requireManagerWrite();\n  await createClient().from("training_plans").delete().eq("id", planId);\n};\n\nexport async function createPlan(']]],
  ["A4 Pruefung nur in einem Zweig (deletePlan)", [[PL,
    "  const me = await requireManagerWrite();\n  const zugang = await pruefePlanZugang(me, { plaene: [planId] });\n  if (!zugang.ok) return zugang;\n  return schreibAktion(\n    \"deletePlan\"",
    "  const me = await requireManagerWrite();\n  if (planId === \"nie\") {\n    const zugang = await pruefePlanZugang(me, { plaene: [planId] });\n    if (!zugang.ok) return zugang;\n  }\n  return schreibAktion(\n    \"deletePlan\""]]],
  ["A4b Pruefung nur in einem Zweig (archiveBlock)", [[BL, ARCH_ALT,
    "  const me = await requireManagerWrite();\n  if (blockId === \"nie\") {\n    const zugang = await pruefePlanZugang(me, { bloecke: [blockId] });\n    if (!zugang.ok) return zugang;\n  }\n  const supabase = createClient();\n  const { error } = await supabase\n    .from(\"training_blocks\")"]]],
  ["A5 Schreiben ueber Pfeil-Helfer vor der Pruefung (archiveBlock)", [[BL,
    ARCH_KOPF + "  const me = await requireManagerWrite();\n",
    "const wegDamit = async (id: string) => { await createClient().from(\"training_blocks\").delete().eq(\"id\", id); };\n" + ARCH_KOPF + "  const me = await requireManagerWrite();\n  await wegDamit(blockId);\n"]]],

  // Umgehung über die Ausnahme `{ zweig }` (setWarmupDone).
  ["Z1 zweig: Betreuer-Zweig nur noch bei done, fremder Athlet sonst ungeprueft", [[TR,
    "  let playerId = me.id;\n  if (targetPlayerId) {",
    "  let playerId = targetPlayerId || me.id;\n  if (targetPlayerId && done) {"]]],
  ["Z2 zweig: Schreiben vor dem Zweig (setWarmupDone)", [[TR,
    "  let playerId = me.id;\n  if (targetPlayerId) {",
    "  let playerId = me.id;\n  await createAdminClient().from(\"warmup_completions\").delete().eq(\"day_id\", dayId);\n  if (targetPlayerId) {"]]],
  ["Z3 neuer Export in training/actions.ts ohne Pruefung", [[TR,
    "export async function setWarmupDone(",
    "export async function warmupFremd(playerId: string, dayId: string) {\n  await requireManagerWrite();\n  await createAdminClient().from(\"warmup_completions\").delete().eq(\"player_id\", playerId).eq(\"day_id\", dayId);\n}\n\nexport async function setWarmupDone("]]],

  // Umgehung über `guarded` (loadDayTemplate).
  ["G1 guarded: Schreiben vor der Pruefung im Rueckruf", [[TP,
    "  return guarded(async () => {\n  const me = await requireManagerWrite();\n  const supabase = createClient();\n  // Tag-Template",
    "  return guarded(async () => {\n  const me = await requireManagerWrite();\n  const supabase = createClient();\n  await supabase.from(\"training_days\").delete().eq(\"plan_id\", planId);\n  // Tag-Template"]]],
  ["G2 guarded: Auswertung im Zweig des Rueckrufs", [[TP,
    "  if (!zugang.ok) return zugang;\n  // ath-pz7.18: Ein Lesefehler hieß „Template ist leer“.",
    "  if (week > 99) {\n    if (!zugang.ok) return zugang;\n  }\n  // ath-pz7.18: Ein Lesefehler hieß „Template ist leer“."]]],
  ["G3 guarded: lokales guarded, das den Rueckruf nicht ruft, Schreiben davor", [[TP,
    "export async function loadDayTemplate(",
    "export async function loadDayTemplate_vorher(planId: string) {\n  return guarded(async () => {\n  const me = await requireManagerWrite();\n  const zugang = await pruefePlanZugang(me, { plaene: [planId] });\n  if (!zugang.ok) return zugang;\n  await createClient().from(\"training_plans\").delete().eq(\"id\", planId);\n  return { ok: true, message: \"\" };\n  });\n}\n\nexport async function loadDayTemplate("]]],

  // Weitere Formen.
  ["V1 Ergebnis ueberschrieben (archiveBlock)", [[BL, ARCH_ALT,
    "  const me = await requireManagerWrite();\n  let zugang = await pruefePlanZugang(me, { bloecke: [blockId] });\n  if (blockId) zugang = { ok: true, ausgelasseneMitglieder: 0, ausgelassenePlaene: 0 };\n  if (!zugang.ok) return zugang;\n  const supabase = createClient();\n  const { error } = await supabase\n    .from(\"training_blocks\")"]]],
  ["V2 Default-Import eines Schreibers vor der Pruefung (archiveBlock)", [[BL,
    ARCH_KOPF + "  const me = await requireManagerWrite();\n",
    ARCH_KOPF + "  const me = await requireManagerWrite();\n  await zzWeg(blockId);\n"],
    [BL, "import { mondayOfWeek } from \"@/lib/week\";", "import { mondayOfWeek } from \"@/lib/week\";\nimport zzWeg from \"@/lib/zz/b\";"]],
    { "src/lib/zz/b.ts": 'import { createClient } from "@/lib/supabase/server";\nexport default async function weg(id: string) {\n  await createClient().from("training_blocks").delete().eq("id", id);\n}\n' }],
  ["V3 Schreiben ueber zwei Importebenen vor der Pruefung (archiveBlock)", [[BL,
    ARCH_KOPF + "  const me = await requireManagerWrite();\n",
    ARCH_KOPF + "  const me = await requireManagerWrite();\n  await zzA(blockId);\n"],
    [BL, "import { mondayOfWeek } from \"@/lib/week\";", "import { mondayOfWeek } from \"@/lib/week\";\nimport { zzA } from \"@/lib/zz/a\";"]],
    { "src/lib/zz/a.ts": 'import { zzC } from "./c";\nexport async function zzA(id: string) {\n  await zzC(id);\n}\n',
      "src/lib/zz/c.ts": 'import { createClient } from "@/lib/supabase/server";\nexport async function zzC(id: string) {\n  await createClient().from("training_blocks").delete().eq("id", id);\n}\n' }],
  ["V4 Namensraum-Import eines Schreibers vor der Pruefung (archiveBlock)", [[BL,
    ARCH_KOPF + "  const me = await requireManagerWrite();\n",
    ARCH_KOPF + "  const me = await requireManagerWrite();\n  await zzNs.zzC(blockId);\n"],
    [BL, "import { mondayOfWeek } from \"@/lib/week\";", "import { mondayOfWeek } from \"@/lib/week\";\nimport * as zzNs from \"@/lib/zz/c\";"]],
    { "src/lib/zz/c.ts": 'import { createClient } from "@/lib/supabase/server";\nexport async function zzC(id: string) {\n  await createClient().from("training_blocks").delete().eq("id", id);\n}\n' }],
];

for (const [name, aenderungen, neueDateien = {}] of M) {
  const orig = new Map();
  let greift = true;
  for (const [rel, alt] of aenderungen) {
    const datei = join(K, rel);
    const text = orig.get(datei) ?? readFileSync(datei, "utf8");
    if (!orig.has(datei)) orig.set(datei, text);
    const n = text.split(alt).length - 1;
    if (n !== 1) { console.log(`## ${name}: ERSETZUNG GREIFT ${n}-mal (${rel})`); greift = false; }
  }
  if (!greift) continue;
  const aktuell = new Map(orig);
  for (const [rel, alt, neu] of aenderungen) {
    const datei = join(K, rel);
    aktuell.set(datei, aktuell.get(datei).replace(alt, neu));
  }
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
  // Angelegte Dateien leeren statt löschen (kein rm); ein leeres Modul exportiert nichts.
  for (const d of angelegt) writeFileSync(d, "");
  const z = (r.stdout + r.stderr).split("\n").filter((x) => /^FAIL|fehlgeschlagen|^OK|Offen|^  src/.test(x)).slice(0, 8);
  console.log(`## ${name} → exit ${r.status}\n   ${z.join("\n   ")}`);
}
