// Mutationen an der KOPIE (kopie/), je eine pro Lauf, nacheinander.
// Aufruf: node mutiere.mjs  → schreibt je Mutation Exitcode und die FAIL-Zeilen.
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const K = join(import.meta.dirname, "kopie");
const M = [
  // [Name, Datei, alt, neu, Testskript]
  ["R1 Admin-Zweig nach der Null-Pruefung", "src/lib/auth/teamZugang.ts",
    '  if (profil.role === "admin") return true;\n  // Trainer, Physio, Athlet: nie, auch mit `staff_teams`-Zeile.\n  if (profil.role !== "athletic_trainer") return false;\n  // `t is not null`\n  if (!teamId) return false;',
    '  if (!teamId) return false;\n  if (profil.role === "admin") return true;\n  if (profil.role !== "athletic_trainer") return false;',
    "scripts/test-plan-zugang.mjs"],
  ["R2 AT auch ueber eigene team_id", "src/lib/auth/teamZugang.ts",
    "  return staffTeamIds.includes(teamId);\n}",
    "  return staffTeamIds.includes(teamId) || profil.team_id === teamId;\n}",
    "scripts/test-plan-zugang.mjs"],
  ["R3 Trainer mit staff_teams plant", "src/lib/auth/teamZugang.ts",
    '  if (profil.role !== "athletic_trainer") return false;\n  // `t is not null`',
    '  if (profil.role !== "athletic_trainer" && profil.role !== "trainer") return false;\n  // `t is not null`',
    "scripts/test-plan-zugang.mjs"],
  ["L1 Tage ohne imPlan", "src/lib/auth/planZugang.ts",
    "tage.every((t) => imPlan(t.plan_id) && darf(teamDesTages(t)))",
    "tage.every((t) => darf(teamDesTages(t)))",
    "scripts/test-plan-zugang.mjs"],
  ["L2 Alternativen ohne imPlan", "src/lib/auth/planZugang.ts",
    "const tag = eins(eins(a.training_exercises)?.training_days);\n        return imPlan(tag?.plan_id) && darf(teamDesTages(tag));",
    "const tag = eins(eins(a.training_exercises)?.training_days);\n        return darf(teamDesTages(tag));",
    "scripts/test-plan-zugang.mjs"],
  ["L3 Mitglieder nach Blockmannschaft gezaehlt", "src/lib/auth/planZugang.ts",
    "mitglieder.filter((m) => !darf(teamDesPlans(m))).length",
    "0",
    "scripts/test-plan-zugang.mjs"],
  ["L4 leere Kennung zugelassen", "src/lib/auth/planZugang.ts",
    "    if (roh.some((id) => !id)) return NEIN;\n",
    "",
    "scripts/test-plan-zugang.mjs"],
  ["L5 Bloecke ohne Vollstaendigkeit", "src/lib/auth/planZugang.ts",
    "if (!vollstaendig(bloecke, listen.bloecke) || ",
    "if (",
    "scripts/test-plan-zugang.mjs"],
  ["L6 imPlan nicht in die Planliste", "src/lib/auth/planZugang.ts",
    "    if (!listen.plaene.includes(frage.imPlan)) listen.plaene.push(frage.imPlan);\n",
    "",
    "scripts/test-plan-zugang.mjs"],
  ["A1 clearCells ohne Pruefung", "src/app/admin/blocks/actions.ts",
    '  const zugang = await pruefePlanZugang(me, { bloecke: [blockId], athleten: cells.map((c) => c.playerId) });\n  if (!zugang.ok) return zugang;\n\n  const supabase = createClient();\n\n',
    '  const supabase = createClient();\n\n',
    "scripts/test-plan-zugang-aufrufe.mjs"],
  ["A2 Auswertung ohne return (setBlockWeekdays)", "src/app/admin/blocks/actions.ts",
    '  if (!zugang.ok) return zugang;\n  const ausgelassen = ausgelassenSatz(zugang.ausgelasseneMitglieder);\n  const b = raw as {\n    start_date: string;\n    weeks_count: number;\n    weekdays: number[] | null;\n  } | null;\n  if (!b) return { ok: false, message: "Block nicht gefunden." };\n\n  const next',
    '  if (!zugang.ok) { /* nichts */ }\n  const ausgelassen = ausgelassenSatz(zugang.ok ? zugang.ausgelasseneMitglieder : 0);\n  const b = raw as {\n    start_date: string;\n    weeks_count: number;\n    weekdays: number[] | null;\n  } | null;\n  if (!b) return { ok: false, message: "Block nicht gefunden." };\n\n  const next',
    "scripts/test-plan-zugang-aufrufe.mjs"],
  ["A3 neue Aktion als export const ohne Pruefung", "src/app/admin/plans/actions.ts",
    "export async function createPlan(",
    'export const loescheAllesFremde = async (planId: string) => {\n  await requireManagerWrite();\n  await createClient().from("training_plans").delete().eq("id", planId);\n};\n\nexport async function createPlan(',
    "scripts/test-plan-zugang-aufrufe.mjs"],
  ["A4 Pruefung nur in einem Zweig (deletePlan)", "src/app/admin/plans/actions.ts",
    "  const me = await requireManagerWrite();\n  const zugang = await pruefePlanZugang(me, { plaene: [planId] });\n  if (!zugang.ok) return zugang;\n  return schreibAktion(\n    \"deletePlan\"",
    "  const me = await requireManagerWrite();\n  if (planId === \"nie\") {\n    const zugang = await pruefePlanZugang(me, { plaene: [planId] });\n    if (!zugang.ok) return zugang;\n  }\n  return schreibAktion(\n    \"deletePlan\"",
    "scripts/test-plan-zugang-aufrufe.mjs"],
  ["A5 Schreiben ueber Pfeil-Helfer vor der Pruefung (archiveBlock)", "src/app/admin/blocks/actions.ts",
    "export async function archiveBlock(blockId: string): Promise<BlockResult> {\n  const me = await requireManagerWrite();\n",
    "const wegDamit = async (id: string) => { await createClient().from(\"training_blocks\").delete().eq(\"id\", id); };\nexport async function archiveBlock(blockId: string): Promise<BlockResult> {\n  const me = await requireManagerWrite();\n  await wegDamit(blockId);\n",
    "scripts/test-plan-zugang-aufrufe.mjs"],
  ["A6 falsche Kennung (copyDay prueft leere Planliste + Block)", "src/app/admin/plans/actions.ts",
    "  // Quelle und Ziel liegen im selben Plan.\n  const zugang = await pruefePlanZugang(me, { plaene: [planId] });",
    "  // Quelle und Ziel liegen im selben Plan.\n  const zugang = await pruefePlanZugang(me, { mannschaften: [\"irgendeine\"] });",
    "scripts/test-plan-zugang-aufrufe.mjs"],
];

for (const [name, rel, alt, neu, test] of M) {
  const datei = join(K, rel);
  const orig = readFileSync(datei, "utf8");
  if (!orig.includes(alt)) { console.log(`## ${name}: ERSETZUNG GREIFT NICHT`); continue; }
  writeFileSync(datei, orig.replace(alt, neu));
  const r = spawnSync("node", [join(K, test)], { cwd: K, encoding: "utf8" });
  writeFileSync(datei, orig);
  const fails = (r.stdout + r.stderr).split("\n").filter((z) => /^FAIL|fehlgeschlagen|^OK|Offen|^  src|Ausnahme/.test(z)).slice(0, 8);
  console.log(`## ${name} → exit ${r.status}\n   ${fails.join("\n   ")}`);
}
