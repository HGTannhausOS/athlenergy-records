// Gegenproben Durchgang 2 (ath-6b9): F1–F5 aus critical Runde 1 an cca2fe0
// und die sieben frueheren (a)–(g), angepasst an den neuen Code.
// Je Mutation: Kopie von src/lib/staff/loeschen.ts (+ actionGuard.ts daneben)
// unter <scratch>/mut2-<name>/, Test gegen die Kopie, Exitcode und FAIL-Zeilen.
// Ausfuehren aus dem Worktree:  node <scratch>/gegenproben-2.mjs [--heil]
import { readFileSync, writeFileSync, mkdirSync, copyFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join, dirname } from "node:path";

const root = process.cwd();
const scratch = dirname(new URL(import.meta.url).pathname);
const original = readFileSync(join(root, "src/lib/staff/loeschen.ts"), "utf8");

const mutationen = [
  // ---- neu ----
  ["F1-konto-kein-erneutes-lesen", "    danach = await z.profilLesen();", "    danach = profil;"],
  ["F2-netzfehler-als-bleibt", "if (antwort.error && !antwort.error.code) {", 'if (antwort.error && antwort.error.code === "nie") {'],
  ["F3-b06-satz-fuer-alle", 'return wiederholbar ? "dienst" : "eintraege";', 'return wiederholbar ? "eintraege" : "eintraege";'],
  ["F4-nicht-mehr-da-verschwiegen", 'const zusatzWeg = nichtMehrDa.length > 0 ? ` Nicht mehr in der Mannschaft: ${namen(nichtMehrDa)}.` : "";', 'const zusatzWeg = "";'],
  ["F5-zahl-als-messung", "`Laut Anmeldedienst ${geklappt.size}", "`${geklappt.size}"],
  // ---- frueher (a)–(g) ----
  ["a-lesefehler-verworfen", "    vorher = await z.spielerLesen();", "    vorher = await z.spielerLesen().catch(() => [] as Konto[]);"],
  ["b1-deleteuser-fehler-verworfen", "const { error } = await z.kontoLoeschen(k.id);", 'await z.kontoLoeschen(k.id); const error = null as KontoAntwort["error"];'],
  ["b2-konto-fehler-verworfen", "const { error } = await z.kontoEntfernen();", 'await z.kontoEntfernen(); const error = null as KontoAntwort["error"];'],
  ["c1-ausnahme-nicht-gefangen", '    } catch (e) {\n      gescheitert.set(k.id, "unklar");\n      fehlerTexte.push(messageOf(e));\n    }', "    } finally {\n    }"],
  ["c2-konto-ausnahme-nicht-gefangen", '  } catch (e) {\n    fehler = messageOf(e);\n    ursache = "unklar";\n  }', '  } catch (e) {\n    throw e;\n    fehler = messageOf(e);\n    ursache = "unklar";\n  }'],
  ["d-mannschaft-vor-den-konten", "  // 2. Jedes Konto, auch nach einem Fehlschlag.", "  await z.mannschaftEntfernen();\n  // 2. Jedes Konto, auch nach einem Fehlschlag."],
  ["e-null-zeilen-als-erfolg", "if (rows.length === 0) {", "if (rows.length < 0) {"],
  ["f1-gezaehlt-aus-deleteuser", "const geloescht = vorher.filter((k) => geklappt.has(k.id) && !noch.has(k.id)).length;", "const geloescht = geklappt.size;"],
  ["f2-gezaehlt-alle", "const geloescht = vorher.filter((k) => geklappt.has(k.id) && !noch.has(k.id)).length;", "const geloescht = vorher.length;"],
  ["g-kein-erneutes-lesen", "    nachher = await z.spielerLesen();", "    nachher = vorher.filter((k) => gescheitert.has(k.id));"],
];

const nurHeil = process.argv[2] === "--heil";
// Optional: nur Mutationen, deren Name mit dem Argument beginnt.
const filter = !nurHeil && process.argv[2] ? process.argv[2] : "";
const liste = nurHeil ? [["heil", "", ""]] : mutationen.filter(([n]) => n.startsWith(filter));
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
  const dir = join(scratch, `mut2-${name}`);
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
