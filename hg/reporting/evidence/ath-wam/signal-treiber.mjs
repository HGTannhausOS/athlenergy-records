// storage ath-wam 2: Startet die echte Probe (scripts/sicherheit/zugang.mjs -q)
// als eigenen Kindprozess, wartet auf einen Zustand, zaehlt die Wegwerfkonten,
// schickt dem Kind (per PID) ein Signal und zaehlt nach dessen Ende erneut.
// Aufruf: node signal-treiber.mjs <repo> <SIGINT|SIGTERM> <anlegen|standA|deaktiviert>
//   anlegen:     sobald mindestens 1 Wegwerfkonto in auth.users steht
//   standA:      sobald die Probe „Stand A“ ausgibt (alle 6 Konten angelegt)
//   deaktiviert: sobald „admin deaktiviert:“ kommt (Konto gesperrt, active = false)
import { spawn, spawnSync } from "node:child_process";
// Optional 4. Argument: anderes Skript (Gegenprobe mit der alten Fassung).
const [repo, sig, wann, skript = "scripts/sicherheit/zugang.mjs"] = process.argv.slice(2);
const SQL = "select (select count(*) from auth.users where email like 'zugang-probe-%@probe.invalid') || ' konten, ' || (select count(*) from public.staff_teams s join auth.users u on u.id = s.profile_id where u.email like 'zugang-probe-%@probe.invalid') || ' staff_teams, ' || (select count(*) from public.profiles p join auth.users u on u.id = p.id where u.email like 'zugang-probe-%@probe.invalid' and not p.active) || ' deaktiviert, ' || (select count(*) from auth.users) || ' alle'";
const zaehle = () => {
  const r = spawnSync("docker", ["exec", "supabase_db_athlenergy", "psql", "-U", "postgres", "-d", "postgres", "-X", "-A", "-t", "-c", SQL], { encoding: "utf8" });
  return r.stdout.trim() || `Fehler: ${r.stderr.trim()}`;
};
const t0 = Date.now();
const log = (s) => console.log(`[${((Date.now() - t0) / 1000).toFixed(1)} s] ${s}`);
log(`vorher: ${zaehle()}`);
const kind = spawn(`${repo}/scripts/stack-env.sh`, ["node", skript, "-q"], { cwd: repo, stdio: ["ignore", "pipe", "pipe"] });
let gesendet = false;
const senden = (grund) => {
  if (gesendet) return;
  gesendet = true;
  log(`Zustand erreicht (${grund}); beim Senden: ${zaehle()}`);
  log(`sende ${sig} an PID ${kind.pid}`);
  kind.kill(sig);
};
let rest = "";
kind.stdout.on("data", (d) => {
  rest += d.toString();
  let i;
  while ((i = rest.indexOf("\n")) >= 0) {
    const zeile = rest.slice(0, i); rest = rest.slice(i + 1);
    log(`kind: ${zeile.slice(0, 120)}`);
    if (wann === "standA" && zeile.startsWith("Stand A")) senden("Stand A");
    if (wann === "deaktiviert" && zeile.startsWith("admin deaktiviert:")) senden("admin deaktiviert");
  }
});
kind.stderr.on("data", (d) => log(`kind stderr: ${d.toString().trim()}`));
let abfrage = null;
if (wann === "anlegen") {
  abfrage = setInterval(() => {
    if (gesendet) return;
    const z = zaehle();
    if (/^[1-9]\d* konten/.test(z)) { clearInterval(abfrage); senden(`erstes Konto: ${z}`); }
  }, 40);
}
kind.on("exit", (code, signal) => {
  if (abfrage) clearInterval(abfrage);
  log(`Kind beendet: Exit ${code}, Signal ${signal}`);
  log(`nachher: ${zaehle()}`);
  if (!gesendet) log("ACHTUNG: Signal nie gesendet");
});
