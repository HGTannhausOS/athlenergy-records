// Durchgang 3: (1) Die Abfragebloecke 0155-a, 0155-hook und 0155-rollen aus
// dem Fahrplan muessen woertlich (mit Praefix „--   “ je Zeile) im Kopf von
// 0155 stehen. (2) Jede dieser Abfragen und die Schritt-1-Abfrage laufen
// lokal, nur lesend (begin read only … rollback), ueber docker exec, ohne URL.
// Aufruf: node abfragen-p3.mjs <fahrplan> <0155-datei>
import { readFileSync } from "node:fs";
import { spawnSync } from "node:child_process";

const [fahrplan, mig] = process.argv.slice(2);
const plan = readFileSync(fahrplan, "utf8");
const kopf = readFileSync(mig, "utf8");
let fehler = 0;

function block(marke) {
  const i = plan.indexOf(`<!-- abfrage: ${marke} -->`);
  if (i < 0) throw new Error(`Marke ${marke} fehlt`);
  const a = plan.indexOf("```sql\n", i) + 7;
  const e = plan.indexOf("```", a);
  return plan.slice(a, e).replace(/\n$/, "");
}

const bloecke = { "0155-a": block("0155-a"), "0155-hook": block("0155-hook"), "0155-rollen": block("0155-rollen") };
for (const [name, sql] of Object.entries(bloecke)) {
  const imKopf = sql.split("\n").map((z) => (z === "" ? "--" : `--   ${z}`)).join("\n");
  const gleich = kopf.includes(imKopf);
  if (!gleich) fehler++;
  console.log(`TEXT ${name}: ${gleich ? "gleich im Kopf von 0155" : "WEICHT AB"}`);
}

// Schritt 1: der sql-Block, der die Zeile 0155 enthaelt.
const s1i = plan.indexOf("('0155', (not");
const s1a = plan.lastIndexOf("```sql\n", s1i) + 7;
const schritt1 = plan.slice(s1a, plan.indexOf("```", s1i));

function lauf(name, sql) {
  const r = spawnSync("docker", ["exec", "-i", "supabase_db_athlenergy", "psql", "-U", "postgres", "-X", "-q", "-v", "ON_ERROR_STOP=1", "-P", "pager=off"],
    { input: `begin read only;\n${sql}\nrollback;\n`, encoding: "utf8" });
  console.log(`===== ${name} (Exit ${r.status})`);
  process.stdout.write(r.stdout);
  if (r.stderr) process.stdout.write(r.stderr);
  if (r.status !== 0) fehler++;
}
lauf("0155-a", bloecke["0155-a"]);
lauf("0155-hook", bloecke["0155-hook"]);
lauf("0155-rollen", bloecke["0155-rollen"]);
lauf("Schritt 1", schritt1);
// Die neue Bedingung einzeln, und ihr Verhalten bei fehlender Funktion:
lauf("Schritt 1, Teil betreute_spieler", "select not coalesce(has_function_privilege('anon', to_regprocedure('public.betreute_spieler()'), 'execute'), false) as betreute_ok, not coalesce(has_function_privilege('anon', to_regprocedure('public.gibt_es_nicht()'), 'execute'), false) as fehlende_funktion_ok;");
console.log(fehler === 0 ? "ALLES GLEICH UND GELAUFEN" : `${fehler} FEHLER`);
process.exit(fehler === 0 ? 0 : 1);
