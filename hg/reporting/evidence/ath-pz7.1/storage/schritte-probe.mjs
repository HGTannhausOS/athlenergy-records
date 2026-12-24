// Probe der Schrittlogik in .github/workflows/ci.yml (ath-pz7.1, storage).
// Liest den Workflow mit js-yaml (liegt im Projekt), prueft den Aufbau und fuehrt die run:-Bloecke
// „Supabase starten…“ und „Migrationen gezaehlt“ WOERTLICH aus, so wie GitHub sie startet
// (bash --noprofile --norc -eo pipefail), mit Attrappen fuer `supabase` und `docker` vorn im PATH.
// Je Schritt ein kaputter und ein heiler Fall. Gepflanzte Schluessel sind erfunden und entstehen
// erst hier zur Laufzeit.
//
//   node schritte-probe.mjs <worktree>
import { spawnSync } from "node:child_process";
import { chmodSync, copyFileSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { tmpdir } from "node:os";
import { join } from "node:path";

const wt = process.argv[2];
const yaml = createRequire(join(wt, "package.json"))("js-yaml");
const wf = yaml.load(readFileSync(join(wt, ".github/workflows/ci.yml"), "utf8"));

let fail = 0, total = 0;
const check = (label, ok, info = "") => {
  total++;
  console.log(`${ok ? "ok  " : "FAIL"} ${label}${!ok && info ? `\n     ${info}` : ""}`);
  if (!ok) fail++;
};

// ---------- Aufbau ----------
console.log("== Aufbau");
check("Ausloeser: nur push auf task/** und entwicklung", JSON.stringify(Object.keys(wf.on)) === '["push"]' && JSON.stringify(wf.on.push.branches) === '["task/**","entwicklung"]');
check("permissions: nur contents: read", JSON.stringify(wf.permissions) === '{"contents":"read"}');
check("defaults run shell bash", wf.defaults?.run?.shell === "bash");
check("concurrency je ref, Abbruch nur auf task/", wf.concurrency.group === "ci-${{ github.ref }}-${{ startsWith(github.ref, 'refs/heads/task/') && 'neuester' || github.run_id }}" && wf.concurrency["cancel-in-progress"] === "${{ startsWith(github.ref, 'refs/heads/task/') }}");
const text = readFileSync(join(wt, ".github/workflows/ci.yml"), "utf8");
check("kein secrets.-Ausdruck", !/secrets\./.test(text));
// Am geparsten Workflow, nicht am Text: der Kopfkommentar nennt das Verbot selbst.
check("kein continue-on-error (Job oder Schritt)", Object.values(wf.jobs).every((j) => !("continue-on-error" in j) && j.steps.every((s) => !("continue-on-error" in s))));
check("kein pull_request_target, kein workflow_dispatch", !/pull_request_target|workflow_dispatch/.test(text));
check("keine Verbindungs-URL (postgres://, postgresql://)", !/postgres(ql)?:\/\//.test(text));
check("kein upload-artifact", !/upload-artifact/.test(text));
const jobs = Object.entries(wf.jobs);
check("zwei Jobs: pruefen, datenbank", JSON.stringify(jobs.map(([k]) => k)) === '["pruefen","datenbank"]');
const SHAS = {
  "actions/checkout": "3d3c42e5aac5ba805825da76410c181273ba90b1",
  "actions/setup-node": "8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce",
  "supabase/setup-cli": "689adcfb80d947100a1eab127289b97d1fb07b13",
};
for (const [name, job] of jobs) {
  check(`${name}: runs-on ubuntu-24.04`, job["runs-on"] === "ubuntu-24.04");
  check(`${name}: timeout-minutes 15`, job["timeout-minutes"] === 15);
  for (const s of job.steps) {
    if (s.uses) {
      const [repo, ref] = s.uses.split("@");
      check(`${name}: ${repo} auf den nachgelesenen SHA gepinnt`, SHAS[repo] === ref, s.uses);
      if (repo === "actions/checkout") check(`${name}: checkout ohne gespeichertes Token`, s.with?.["persist-credentials"] === false);
      if (repo === "actions/setup-node") check(`${name}: Node 22.24.0`, s.with?.["node-version"] === "22.24.0");
      if (repo === "supabase/setup-cli") check(`${name}: CLI 2.109.1`, s.with?.version === "2.109.1");
    }
  }
}
const pruefen = wf.jobs.pruefen, db = wf.jobs.datenbank;
check("pruefen: TZ Europe/Berlin", pruefen.env?.TZ === "Europe/Berlin");
// Die Begruendung des Timeouts steht am Job: gemessene Spanne, Laeufe, Faktor zum Hoechstwert
// (Durchgang 3). Die Faktoren rechnet die Probe selbst aus den Messwerten des Briefs.
const sek = (t) => { const [m, s] = t.split(":").map(Number); return m * 60 + s; };
const faktor = (werte) => (900 / Math.max(...werte.map(sek))).toFixed(1).replace(".", ",");
const fPruefen = faktor(["6:30", "5:13", "7:45", "6:01"]), fDatenbank = faktor(["6:04", "1:53"]);
const erwartet = {
  pruefen: ["51479882769", "51571552594", "51571552724", "51575173272", "5 min 13 s bis 7 min 45 s", "1 min 53 s bis\n    # 6 min 4 s", `${fPruefen}-Fache des Hoechstwerts`],
  datenbank: ["6 min 4 s", `${fDatenbank}-Fache`],
};
for (const name of ["pruefen", "datenbank"]) {
  const zeilen = text.split("\n");
  const kopfZeile = zeilen.findIndex((l) => l === `  ${name}:`);
  const ende = zeilen.findIndex((l, i) => i > kopfZeile && /^    timeout-minutes:/.test(l));
  const block = zeilen.slice(kopfZeile, ende).join("\n");
  const fehlt = erwartet[name].filter((s) => !block.includes(s));
  check(`${name}: Kommentar nennt Spanne, Laeufe und Faktor (${name === "pruefen" ? fPruefen : fDatenbank})`,
    kopfZeile >= 0 && ende > kopfZeile && fehlt.length === 0, `fehlt: ${fehlt.join(" | ")}`);
  check(`${name}: kein alter Faktor 2,3`, !block.includes("2,3"));
}
const lauf = (job, run) => job.steps.find((s) => s.run === run);
check("pruefen: npm ci, playwright --with-deps chromium, check.mjs -q, next build",
  ["npm ci", "npx playwright install --with-deps chromium", "node scripts/check.mjs -q", "npx next build"].every((r) => lauf(pruefen, r)));
const build = lauf(pruefen, "npx next build");
check("build: if !cancelled()", build.if === "${{ !cancelled() }}");
check("build: Platzhalter nicht in Tokenform", !/eyJ|sb_secret_/.test(JSON.stringify(build.env)));
check("datenbank: psql --version als eigener Schritt", !!lauf(db, "psql --version"));
check("datenbank: Demo-Daten ueber den Wrapper", !!lauf(db, "scripts/stack-env.sh node scripts/lokal-aufsetzen.mjs"));
check("datenbank: Angriffsproben", !!lauf(db, "node scripts/sicherheit/angriffe.mjs"));
const namen = db.steps.map((s) => s.name);
check("datenbank: Reihenfolge Start, Zaehlung, Demo-Daten, Proben",
  ["Supabase starten, Migrationen von null", "Migrationen gezaehlt", "Demo-Daten", "Angriffsproben"].every((n, i, a) => i === 0 || namen.indexOf(a[i - 1]) < namen.indexOf(n)));

// ---------- Attrappen ----------
const tmp = mkdtempSync(join(tmpdir(), "ci-schritte-"));
process.on("exit", () => rmSync(tmp, { recursive: true, force: true }));
const bin = join(tmp, "bin");
mkdirSync(bin);
const kopf = "ey" + "J";
const SCHLUESSEL = `${kopf}ERFUNDENaaaaaaaaaa.${kopf}ERFUNDENbbbbbbbbbb.ERFUNDENsig`;
writeFileSync(join(tmp, "schluessel"), SCHLUESSEL);
writeFileSync(join(bin, "supabase"), `#!/bin/bash
[ "$1" = "start" ] || { echo "attrappe: unerwarteter Aufruf $*" >&2; exit 64; }
echo "ANON_KEY=$(cat "$ATTRAPPE/schluessel")"
case "$MODUS" in
  ok) exit 0 ;;
  sqlfehler) printf '%s\\n' 'Applying migration 0153_kaputt.sql...' 'ERROR: syntax error at or near "selec" (SQLSTATE 42601)' 'At statement: 0' 'selec 1' >&2; exit 1 ;;
  mitschluessel) printf '%s\\n' 'Applying migration 0153_kaputt.sql...' "ERROR: kaputt SERVICE_ROLE_KEY=$(cat "$ATTRAPPE/schluessel")" >&2; exit 1 ;;
  stumm) printf '%s\\n' 'irgendwas' 'nochwas' >&2; exit 1 ;;
esac
`);
writeFileSync(join(bin, "docker"), `#!/bin/bash
[ "$1 $2" = "exec supabase_db_athlenergy" ] || { echo "attrappe: unerwarteter Aufruf $*" >&2; exit 64; }
case "$DOCKER" in
  zahl:*) echo "\${DOCKER#zahl:}" ;;
  kaputt) echo "Error response from daemon: No such container" >&2; exit 1 ;;
  text) echo "abc" ;;
esac
`);
chmodSync(join(bin, "supabase"), 0o755);
chmodSync(join(bin, "docker"), 0o755);

// Arbeitsordner wie ein Checkout: das Zaehlwerkzeug, die Musterdatei, n Migrationsdateien.
let nr = 0;
function arbeitsordner(dateien, { mitWerkzeug = true } = {}) {
  const d = join(tmp, `wt-${++nr}`);
  mkdirSync(join(d, "scripts"), { recursive: true });
  mkdirSync(join(d, "team"));
  mkdirSync(join(d, "supabase/migrations"), { recursive: true });
  if (mitWerkzeug) copyFileSync(join(wt, "scripts/zaehle-geheimnisse.mjs"), join(d, "scripts/zaehle-geheimnisse.mjs"));
  copyFileSync(join(wt, "team/stateful-commands.json"), join(d, "team/stateful-commands.json"));
  for (const f of dateien) writeFileSync(join(d, "supabase/migrations", f), "select 1;\n");
  return d;
}
const n152 = Array.from({ length: 152 }, (_, i) => `${String(i + 1).padStart(4, "0")}_m.sql`);

function schritt(name, cwd, env) {
  const run = db.steps.find((s) => s.name === name).run;
  const datei = join(tmp, `schritt-${++nr}.sh`);
  writeFileSync(datei, run);
  const r = spawnSync("bash", ["--noprofile", "--norc", "-eo", "pipefail", datei], {
    cwd, encoding: "utf8", timeout: 30000,
    env: { ...process.env, PATH: `${bin}:${process.env.PATH}`, ATTRAPPE: tmp, RUNNER_TEMP: tmp, ...env },
  });
  const out = (r.stdout ?? "") + (r.stderr ?? "");
  return { status: r.status, out, leck: out.includes("ERFUNDENaaaa") || out.includes("ERFUNDENbbbb") };
}
const zeige = (r) => console.log(r.out.trimEnd().split("\n").map((l) => `     | ${l}`).join("\n"));

console.log("\n== Schritt „Supabase starten, Migrationen von null“");
const START = "Supabase starten, Migrationen von null";
let r = schritt(START, arbeitsordner(n152), { MODUS: "ok" });
console.log("  heil: Start gelingt, stdout traegt einen Schluessel"); zeige(r);
check("Start ok: Ausgang 0", r.status === 0);
check("Start ok: Schluessel aus stdout nicht im Protokoll", !r.leck);

r = schritt(START, arbeitsordner(n152), { MODUS: "sqlfehler" });
console.log("  kaputt: Migration mit SQL-Fehler, stderr ohne Schluessel"); zeige(r);
check("SQL-Fehler: Ausgang 1", r.status === 1);
check("SQL-Fehler: Fehlerzeile und Migration sichtbar", r.out.includes("ERROR: syntax error") && r.out.includes("0153_kaputt.sql") && r.out.includes("At statement"));
check("SQL-Fehler: kein Schluessel", !r.leck);

r = schritt(START, arbeitsordner(n152), { MODUS: "mitschluessel" });
console.log("  kaputt: Start scheitert, stderr traegt einen Schluessel"); zeige(r);
check("Schluessel in stderr: Ausgang 1", r.status === 1);
check("Schluessel in stderr: nur die Zahl, keine Zeile", r.out.includes("enthaelt 1 Stellen") && !r.out.includes("0153_kaputt"));
check("Schluessel in stderr: kein Schluessel", !r.leck);

r = schritt(START, arbeitsordner(n152, { mitWerkzeug: false }), { MODUS: "sqlfehler" });
console.log("  kaputt: Start scheitert, Zaehlwerkzeug fehlt (schliesst bei Fehler)"); zeige(r);
check("ohne Zaehlwerkzeug: Ausgang 1", r.status === 1);
check("ohne Zaehlwerkzeug: nichts aus stderr gezeigt", !r.out.includes("0153_kaputt") && r.out.includes("nicht zaehlen"));

r = schritt(START, arbeitsordner(n152), { MODUS: "stumm" });
console.log("  kaputt: Start scheitert ohne Zeile in Fehlerform"); zeige(r);
check("ohne Fehlerzeile: Ausgang 1 und Hinweis", r.status === 1 && r.out.includes("(keine; die Fehlerausgabe hat"));

console.log("\n== Schritt „Migrationen gezaehlt“");
const ZAEHL = "Migrationen gezaehlt";
r = schritt(ZAEHL, arbeitsordner(n152), { DOCKER: "zahl:152" });
console.log("  heil: 152 Dateien, 152 eingespielt"); zeige(r);
check("gleich: Ausgang 0, beide Zahlen", r.status === 0 && r.out.includes("152 eingespielt, 152 Dateien"));

r = schritt(ZAEHL, arbeitsordner([...n152, "0153-ohne-unterstrich.sql"]), { DOCKER: "zahl:152" });
console.log("  kaputt: 153 Dateien, eine davon uebersprungen (152 eingespielt)"); zeige(r);
check("ungleich: Ausgang 1, beide Zahlen", r.status === 1 && r.out.includes("152 eingespielt, 153 Dateien"));

r = schritt(ZAEHL, arbeitsordner(n152), { DOCKER: "zahl:151" });
check("weniger eingespielt (151 von 152): Ausgang 1", r.status === 1 && r.out.includes("151 eingespielt, 152 Dateien"));

r = schritt(ZAEHL, arbeitsordner([]), { DOCKER: "zahl:0" });
console.log("  kaputt: keine Datei, 0 eingespielt (zwei leere Seiten)"); zeige(r);
check("0 = 0: Ausgang 1", r.status === 1 && r.out.includes("Keine Migrationsdatei"));

r = schritt(ZAEHL, arbeitsordner(n152), { DOCKER: "kaputt" });
console.log("  kaputt: Container antwortet nicht"); zeige(r);
check("Abfrage scheitert: Ausgang 1", r.status === 1 && r.out.includes("liess sich nicht abfragen"));

r = schritt(ZAEHL, arbeitsordner(n152), { DOCKER: "text" });
check("Abfrage liefert keine Zahl: Ausgang 1", r.status === 1 && r.out.includes("keine Zahl"));

console.log(`\n${fail === 0 ? "OK" : "ROT"} – ${total - fail} von ${total} Pruefungen gruen`);
process.exit(fail === 0 ? 0 : 1);
