// Gegenproben (a)–(g) fuer scripts/test-loeschen.mjs, Plan ath-6b9 „Controls per layer“.
// Je Mutation: Kopie von src/lib/staff/loeschen.ts (+ actionGuard.ts daneben)
// unter <scratch>/mut-<name>/, Test gegen die Kopie, Exitcode und FAIL-Zeilen.
// Ausfuehren aus dem Worktree:  node <scratch>/gegenproben.mjs
import { readFileSync, writeFileSync, mkdirSync, copyFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join, dirname } from "node:path";

const root = process.cwd();
const scratch = dirname(new URL(import.meta.url).pathname);
const original = readFileSync(join(root, "src/lib/staff/loeschen.ts"), "utf8");

const mutationen = [
  ["a-lesefehler-verworfen", "    vorher = await z.spielerLesen();", "    vorher = await z.spielerLesen().catch(() => [] as Konto[]);"],
  ["b1-deleteuser-fehler-verworfen", "const { error } = await z.kontoLoeschen(k.id);", "await z.kontoLoeschen(k.id); const error = null as DbFehler;"],
  ["b2-konto-fehler-verworfen", "const { error } = await z.kontoEntfernen();", "await z.kontoEntfernen(); const error = null as DbFehler;"],
  ["c1-ausnahme-nicht-gefangen", "    } catch (e) {\n      gescheitert.add(k.id);\n      fehlerTexte.push(messageOf(e));\n    }", "    } finally {\n    }"],
  ["c2-konto-ausnahme-nicht-gefangen", "  } catch (e) {\n    return {\n      ok: false,\n      zeile: \"unbekannt\",\n      message: `Ob das Konto", "  } catch (e) {\n    throw e;\n    return {\n      ok: false,\n      zeile: \"unbekannt\",\n      message: `Ob das Konto"],
  ["d-mannschaft-vor-den-konten", "  // 2. Jedes Konto, auch nach einem Fehlschlag.", "  await z.mannschaftEntfernen();\n  // 2. Jedes Konto, auch nach einem Fehlschlag."],
  ["e-null-zeilen-als-erfolg", "if (rows.length === 0) {", "if (rows.length < 0) {"],
  ["f1-gezaehlt-aus-deleteuser", "const geloescht = vorher.filter((k) => geklappt.has(k.id) && !noch.has(k.id)).length;", "const geloescht = geklappt.size;"],
  ["f2-gezaehlt-alle", "const geloescht = vorher.filter((k) => geklappt.has(k.id) && !noch.has(k.id)).length;", "const geloescht = vorher.length;"],
  ["g-kein-erneutes-lesen", "    nachher = await z.spielerLesen();", "    nachher = vorher.filter((k) => gescheitert.has(k.id));"],
];

const nurHeil = process.argv[2] === "--heil";
const liste = nurHeil ? [["heil", "", ""]] : mutationen;
for (const [name, alt, neu] of liste) {
  let text = original;
  if (alt) {
    const n = original.split(alt).length - 1;
    if (n !== 1) {
      console.log(`== ${name}: Ersetzungstext ${n}-mal gefunden – Gegenprobe UNGUELTIG`);
      continue;
    }
    text = original.replace(alt, neu);
  }
  const dir = join(scratch, `mut-${name}`);
  mkdirSync(join(dir, "staff"), { recursive: true });
  writeFileSync(join(dir, "staff", "loeschen.ts"), text);
  copyFileSync(join(root, "src/lib/actionGuard.ts"), join(dir, "actionGuard.ts"));
  const r = spawnSync("node", ["scripts/test-loeschen.mjs", join(dir, "staff", "loeschen.ts")], { cwd: root, encoding: "utf8" });
  const fails = (r.stderr || "").split("\n").filter((l) => l.startsWith("FAIL"));
  const schluss = (r.stdout || "").trim().split("\n").pop();
  console.log(`== ${name}: exit ${r.status} · ${schluss}`);
  for (const f of fails) console.log(`   ${f}`);
  if (r.status !== 0 && fails.length === 0) console.log((r.stderr || "").slice(0, 800));
}
