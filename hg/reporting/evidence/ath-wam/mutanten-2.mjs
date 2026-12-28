// Mutanten (ath-wam backend 2) auf der KOPIE im Scratch-Ordner, nie im
// Arbeitsbaum. Je Mutante: eine Ersetzung, die genau einmal greifen muss,
// ein Lauf von kopie/scripts/test-zugang-gesperrt.mjs, Datei zurueck.
// Aufruf: node mutanten-2.mjs   (aus dem Arbeitsbaum, damit npx tsc dort liegt)
import { readFileSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { join } from "node:path";

const K = "/Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-wam/backend/kopie";
const SPERRE = '  if (kontoGesperrt(p)) redirect("/expired");\n';
const RET = "  return { profil: p, mannschaft: team?.name ?? null };\n";

const M = [
  // --- Punkt 2: requireUser ---
  ["M1  auth.ts: Sperre der App entfernt", "src/lib/auth.ts", [[SPERRE, ""]]],
  ["M1b auth.ts: Sperre vor dem keine-zeile-Ausgang", "src/lib/auth.ts", [[SPERRE, ""], ['  if (lesen === "keine-zeile") redirect("/login");\n', SPERRE + '  if (lesen === "keine-zeile") redirect("/login");\n']]],
  ["M1c auth.ts: Sperre nach dem return", "src/lib/auth.ts", [[SPERRE, ""], [RET, RET + SPERRE]]],
  ["M1d auth.ts: Sperre nach der Passwort-Weiterleitung", "src/lib/auth.ts", [[SPERRE, ""], ['  if (p.must_change_password) redirect("/change-password");\n', '  if (p.must_change_password) redirect("/change-password");\n' + SPERRE]]],
  ["M1e auth.ts: Sperre in requireManager statt requireUserMitMannschaft", "src/lib/auth.ts", [[SPERRE, ""], ["  const profile = await requireUser();\n  if (!(MANAGER_ROLES", "  const profile = await requireUser();\n  const p = profile;\n" + SPERRE + "  if (!(MANAGER_ROLES"]]],
  ["M1f auth.ts: alte zweite Antwort p.active === false", "src/lib/auth.ts", [[SPERRE, '  if (p.active === false) redirect("/expired");\n']]],
  ["M1g auth.ts: Sperre unter falscher Bedingung", "src/lib/auth.ts", [[SPERRE, '  if (p.role === "player") if (kontoGesperrt(p)) redirect("/expired");\n']]],
  // --- Punkt 2: Server-Aktionen ---
  ["A1  setNickname: App-Sperre entfernt", "src/app/nickname/actions.ts", [[' || (eigen.data != null && kontoGesperrt(eigen.data))', ""]]],
  ["A2  setNickname: Dienstschluessel vor der Pruefung", "src/app/nickname/actions.ts", [['  if (!user) return { ok: false, message: "Nicht angemeldet." };\n', '  if (!user) return { ok: false, message: "Nicht angemeldet." };\n  const vorab = createAdminClient(); void vorab;\n']]],
  ["A3  setOwnUsername: alte zweite Antwort profile?.active === false", "src/app/change-password/actions.ts", [["(profile != null && kontoGesperrt(profile))", "profile?.active === false"]]],
  ["A4  setOwnUsername: Dienstschluessel vor der Pruefung", "src/app/change-password/actions.ts", [['  if (!user) return { ok: false, message: "Nicht angemeldet." };\n', '  if (!user) return { ok: false, message: "Nicht angemeldet." };\n  const vorab = createAdminClient(); void vorab;\n']]],
  ["A5  setNickname: liest active nicht mit", "src/app/nickname/actions.ts", [['.select("id, active")', '.select("id")']]],
  // --- Punkt 3: throwOnError / head ---
  ["M4  auth.ts: .single().throwOnError()", "src/lib/auth.ts", [["    .single();\n", "    .single().throwOnError();\n"]]],
  ["M4b page.tsx: .single().throwOnError()", "src/app/page.tsx", [["    .single();\n", "    .single().throwOnError();\n"]]],
  ["M4c page.tsx: head: true", "src/app/page.tsx", [['.select("role, active, must_change_password, consent_accepted_at")', '.select("role, active, must_change_password, consent_accepted_at", { head: true })']]],
  ["M4d auth.ts: throwOnError in einer Variablen davor", "src/lib/auth.ts", [['  const antwort = await supabase\n    .from("profiles")\n', '  const basis = supabase.from("profiles").throwOnError();\n  const antwort = await basis\n']]],
  ["M4e setNickname: .maybeSingle().throwOnError()", "src/app/nickname/actions.ts", [['.eq("id", user.id).maybeSingle();', '.eq("id", user.id).maybeSingle().throwOnError();']]],
  // --- Bibliothek ---
  ["L1  kontoGesperrt sagt immer nein", "src/lib/auth/zugangGesperrt.ts", [["  return konto.active === false;\n", "  return false && konto.active === false;\n"]]],
  ["L2  kontoGesperrt: fehlender Wert sperrt", "src/lib/auth/zugangGesperrt.ts", [["  return konto.active === false;\n", "  return konto.active !== true;\n"]]],
];

function lauf() {
  const r = spawnSync("node", [join(K, "scripts/test-zugang-gesperrt.mjs")], { encoding: "utf8", timeout: 120000 });
  const zeilen = `${r.stdout}${r.stderr}`.split("\n").filter(Boolean);
  return { code: r.status, zeilen };
}

const nur = process.argv[2];
const aus = lauf();
console.log(`Ausgang (Kopie unveraendert): exit ${aus.code}, ${aus.zeilen.at(-1)}`);
if (aus.code !== 0) process.exit(1);
for (const [name, datei, ersetzungen] of M) {
  if (nur && !name.startsWith(nur)) continue;
  const pfad = join(K, datei);
  const orig = readFileSync(pfad, "utf8");
  let t = orig;
  for (const [von, nach] of ersetzungen) {
    const n = t.split(von).length - 1;
    if (n !== 1) { console.log(`${name}: Ersetzung greift ${n}-mal – Mutante ungueltig`); process.exitCode = 1; t = null; break; }
    t = t.replace(von, () => nach);
  }
  if (t == null) continue;
  writeFileSync(pfad, t);
  try {
    const r = lauf();
    const rot = r.zeilen.filter((z) => z.startsWith("FAIL"));
    console.log(`\n${name}: exit ${r.code}, ${r.code === 0 ? "UEBERLEBT" : "rot"} – ${r.zeilen.at(-1)}`);
    for (const z of rot) console.log(`    ${z}`);
    if (r.code === 0) process.exitCode = 1;
  } finally {
    writeFileSync(pfad, orig);
  }
}
const ende = lauf();
console.log(`\nKopie zurueckgesetzt: exit ${ende.code}, ${ende.zeilen.at(-1)}`);
