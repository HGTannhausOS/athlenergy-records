// Zweite Runde: A2 und A4 an archiveBlock (ohne Kopplung an den deletePlan-Selbsttest).
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const K = join(import.meta.dirname, "kopie");
const ALT = "  const me = await requireManagerWrite();\n  const zugang = await pruefePlanZugang(me, { bloecke: [blockId] });\n  if (!zugang.ok) return zugang;\n  const supabase = createClient();\n  const { error } = await supabase\n    .from(\"training_blocks\")";
const M = [
  ["A2 Auswertung ohne return (archiveBlock)",
    "  const me = await requireManagerWrite();\n  const zugang = await pruefePlanZugang(me, { bloecke: [blockId] });\n  if (!zugang.ok) console.log(\"egal\");\n  const supabase = createClient();\n  const { error } = await supabase\n    .from(\"training_blocks\")"],
  ["A4 Pruefung nur in einem Zweig (archiveBlock)",
    "  const me = await requireManagerWrite();\n  if (blockId === \"nie\") {\n    const zugang = await pruefePlanZugang(me, { bloecke: [blockId] });\n    if (!zugang.ok) return zugang;\n  }\n  const supabase = createClient();\n  const { error } = await supabase\n    .from(\"training_blocks\")"],
];
const datei = join(K, "src/app/admin/blocks/actions.ts");
for (const [name, neu] of M) {
  const orig = readFileSync(datei, "utf8");
  const n = orig.split(ALT).length - 1;
  if (n !== 1) { console.log(`## ${name}: ERSETZUNG GREIFT ${n}-mal`); continue; }
  writeFileSync(datei, orig.replace(ALT, neu));
  const r = spawnSync("node", [join(K, "scripts/test-plan-zugang-aufrufe.mjs")], { cwd: K, encoding: "utf8" });
  writeFileSync(datei, orig);
  const z = (r.stdout + r.stderr).split("\n").filter((x) => /^FAIL|fehlgeschlagen|^OK|Offen|^  src/.test(x)).slice(0, 8);
  console.log(`## ${name} → exit ${r.status}\n   ${z.join("\n   ")}`);
}
