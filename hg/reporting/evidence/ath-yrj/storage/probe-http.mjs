// Probe ath-yrj / 0172 ueber die Datenschnittstelle, wie die App deaktiviert.
//
//   scripts/stack-env.sh node <scratch>/probe-http.mjs
//
// Legt ein Wegwerfkonto an (Anmeldedienst, Dienstschluessel), gibt ihm
// Zyklus-Freigaben an zwei zustaendige Demo-Betreuer und die VBG-Freigabe,
// und ruft dann lib/staff/aktivSchalten (kompiliert aus dem Repo) mit genau
// den Zugriffen der Aktionen:
//   toggleActive          src/app/admin/players/actions.ts:382-386
//   setPlayerActiveAsAT   src/app/hub/actions.ts:876-880
// Am Ende wird das Konto geloescht (Kaskade ueber player_id nimmt seine
// Freigaben, Einstellungen und Protokollzeilen mit), auch nach einem Fehler.
// Die kaputte Fassung (ohne Ausloeser) prueft angriffe.mjs Abschnitt 15 in
// einer zurueckgerollten Transaktion; hier nichts Globales abschalten.
import { execFileSync } from "node:child_process";
import { mkdtempSync, existsSync } from "node:fs";
import { join, resolve } from "node:path";
import { createRequire } from "node:module";
import { randomUUID } from "node:crypto";

const ROOT = resolve(process.cwd());
const require = createRequire(join(ROOT, "package.json"));
const { createClient } = require("@supabase/supabase-js");

const OHNE = false;
const url = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
if (!url || !key || !/^http:\/\/(127\.0\.0\.1|localhost):/.test(url)) {
  console.error("Kein lokaler Stack (scripts/stack-env.sh)");
  process.exit(2);
}
const admin = createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false } });

// aktivSchalten aus dem Repo kompilieren (wie scripts/test-aktiv-schalten.mjs)
const out = mkdtempSync(join(process.env.TMPDIR ?? "/tmp", "ath-yrj-aktiv-"));
execFileSync("npx", ["tsc", join(ROOT, "src/lib/staff/aktivSchalten.ts"), "--outDir", out, "--rootDir", join(ROOT, "src/lib"),
  "--module", "commonjs", "--target", "es2020", "--lib", "es2020,dom", "--skipLibCheck", "--strict"], { cwd: ROOT, stdio: "pipe" });
const built = join(out, "staff", "aktivSchalten.js");
if (!existsSync(built)) { console.error("aktivSchalten nicht gebaut"); process.exit(2); }
const { aktivSchalten } = require(built);

const psql = (sql) => execFileSync("docker", ["exec", "supabase_db_athlenergy", "psql", "-U", "postgres", "-AtX", "-v", "ON_ERROR_STOP=1", "-c", sql], { stdio: ["ignore", "pipe", "pipe"] }).toString().trim();
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

// Zustaendige Demo-Betreuer der Mannschaft von Anna Frei (lokal gelesen)
const TEAM = "4f176e84-51ea-4f48-8877-373412f500ca";
const S1 = "50de24eb-4b79-41d4-acf1-9c04f01a2944"; // athletic_trainer
const S2 = "71a3d55c-25f6-4a7d-b36d-d38932ca7f99"; // physio

let fail = 0, n = 0;
const pruef = (name, gut, detail = "") => { n++; if (!gut) fail++; console.log(`${gut ? "ok        " : "!!! FALSCH"} ${name}${gut ? "" : ` (${detail})`}`); };

let id = null;
const andereVorher = psql("select count(*) || '|' || coalesce(md5(string_agg(id::text, ',' order by id)), '') from cycle_access_grants");

async function zustand() {
  const [g, s, l, p, u] = await Promise.all([
    admin.from("cycle_access_grants").select("staff_id, category").eq("player_id", id),
    admin.from("cycle_settings").select("vbg_export_ok, vbg_export_at").eq("player_id", id).maybeSingle(),
    admin.from("cycle_access_log").select("staff_id, category, action").eq("player_id", id),
    admin.from("profiles").select("active").eq("id", id).maybeSingle(),
    admin.auth.admin.getUserById(id),
  ]);
  for (const r of [g, s, l, p]) if (r.error) throw new Error(`Lesen: ${r.error.message}`);
  if (u.error) throw new Error(`Anmeldedienst: ${u.error.message}`);
  const gebannt = !!u.data.user.banned_until && new Date(u.data.user.banned_until) > new Date();
  return {
    freigaben: g.data.length,
    vbg: s.data?.vbg_export_ok ?? null,
    vbgAtLeer: s.data ? s.data.vbg_export_at == null : null,
    autoDeakt: l.data.filter((x) => x.action === "auto_revoke_deactivated").length,
    log: l.data.length,
    aktiv: p.data?.active ?? null,
    gebannt,
  };
}
async function freigeben() {
  const ins = await admin.from("cycle_access_grants").upsert(
    [{ player_id: id, staff_id: S1, category: "detail" }, { player_id: id, staff_id: S1, category: "contraceptive" }, { player_id: id, staff_id: S2, category: "detail" }],
    { onConflict: "player_id,staff_id,category", ignoreDuplicates: true });
  if (ins.error) throw new Error(`Freigabe: ${ins.error.message}`);
  const vbg = await admin.from("cycle_settings").upsert({ player_id: id, vbg_export_ok: true, vbg_export_at: new Date().toISOString() }, { onConflict: "player_id" });
  if (vbg.error) throw new Error(`VBG: ${vbg.error.message}`);
}
// Genau die Zugriffe der Aktionen; `roh` haelt die Antwort von profilSetzen fest.
let roh = null;
const zugriffe = (weg, aktiv) => ({
  aktiv,
  sperreSetzen: (gesperrt) => admin.auth.admin.updateUserById(id, { ban_duration: gesperrt ? "876000h" : "none" }),
  profilSetzen: async (a) => { const r = await admin.from("profiles").update({ active: a }).eq("id", id); roh = { weg, error: r.error, status: r.status }; return r; },
  ...(weg === "setPhysioActiveAsAT" ? { erfolg: aktiv ? "Aktiviert." : "Deaktiviert." } : {}),
});

try {
  if (OHNE) { psql("alter table public.profiles disable trigger cycle_freigaben_deaktiviert"); console.log("HINWEIS    kaputte Fassung: Ausloeser fuer diese Probe abgeschaltet"); }
  const neu = await admin.auth.admin.createUser({ email: `ath-yrj-probe-${randomUUID().slice(0, 8)}@example.invalid`, password: randomUUID(), email_confirm: true, user_metadata: { name: "ath-yrj Probe" } });
  if (neu.error) throw new Error(`Konto anlegen: ${neu.error.message}`);
  id = neu.data.user.id;
  if (!UUID.test(id)) throw new Error("Kennung keine UUID");
  const setz = await admin.from("profiles").update({ gender: "female", team_id: TEAM }).eq("id", id);
  if (setz.error) throw new Error(`Profil: ${setz.error.message}`);

  // ---- Weg 1: toggleActive (Admin) ----
  await freigeben();
  let z = await zustand();
  if (z.freigaben !== 3 || z.vbg !== true || !z.aktiv) throw new Error(`Vorbereitung: ${JSON.stringify(z)}`);
  let r = await aktivSchalten(zugriffe("toggleActive", false));
  z = await zustand();
  pruef("toggleActive deaktiviert: Ergebnis ok", r.ok === true, JSON.stringify(r));
  pruef("toggleActive deaktiviert: Profil inaktiv, Anmeldung gesperrt", z.aktiv === false && z.gebannt, JSON.stringify(z));
  pruef("toggleActive deaktiviert: alle 3 Freigaben beendet", z.freigaben === 0, `${z.freigaben} stehen`);
  pruef("toggleActive deaktiviert: 3 Protokolleintraege auto_revoke_deactivated", z.autoDeakt === 3, `${z.autoDeakt}`);
  pruef("toggleActive deaktiviert: VBG-Freigabe aus, Zeitpunkt leer", z.vbg === false && z.vbgAtLeer === true, JSON.stringify(z));

  // Reaktivieren gibt nichts zurueck
  r = await aktivSchalten(zugriffe("toggleActive", true));
  z = await zustand();
  pruef("toggleActive reaktiviert: Ergebnis ok, Profil aktiv, Anmeldung frei", r.ok === true && z.aktiv === true && !z.gebannt, JSON.stringify({ r, z }));
  pruef("reaktiviert: keine Freigabe zurueck", z.freigaben === 0, `${z.freigaben}`);
  pruef("reaktiviert: VBG-Freigabe bleibt aus", z.vbg === false, `${z.vbg}`);
  pruef("reaktiviert: kein weiterer Protokolleintrag", z.log === 3, `${z.log}`);

  // Andere Aenderungen am Profil loesen nichts aus
  await freigeben();
  for (const [name, satz] of [["Name", { name: "ath-yrj Probe 2" }], ["Verletzungsstatus", { injury_status: "limited" }], ["active true auf true", { active: true }], ["Mannschaft (gleich)", { team_id: TEAM }]]) {
    const u = await admin.from("profiles").update(satz).eq("id", id);
    if (u.error) throw new Error(`${name}: ${u.error.message}`);
    z = await zustand();
    pruef(`Aenderung ${name}: Freigaben und VBG bleiben`, z.freigaben === 3 && z.vbg === true && z.log === 3, JSON.stringify(z));
  }

  // ---- Weg 2: setPlayerActiveAsAT (Athletiktrainer) ----
  r = await aktivSchalten(zugriffe("setPlayerActiveAsAT", false));
  z = await zustand();
  pruef("setPlayerActiveAsAT deaktiviert: Ergebnis ok, Profil inaktiv", r.ok === true && z.aktiv === false, JSON.stringify({ r, z }));
  pruef("setPlayerActiveAsAT deaktiviert: alle 3 Freigaben beendet, 3 neue Eintraege", z.freigaben === 0 && z.autoDeakt === 6, JSON.stringify(z));
  pruef("setPlayerActiveAsAT deaktiviert: VBG-Freigabe aus", z.vbg === false, `${z.vbg}`);
  // Noch einmal deaktivieren (false auf false): kein Uebergang, nichts
  await freigeben();
  const nochmal = await admin.from("profiles").update({ active: false }).eq("id", id);
  if (nochmal.error) throw new Error(`nochmal: ${nochmal.error.message}`);
  z = await zustand();
  pruef("false auf false: kein Uebergang, die (vom Dienstzugang neu gesetzten) Freigaben bleiben", z.freigaben === 3 && z.autoDeakt === 6, JSON.stringify(z));
  r = await aktivSchalten(zugriffe("setPlayerActiveAsAT", true));
  pruef("setPlayerActiveAsAT reaktiviert: Ergebnis ok", r.ok === true, JSON.stringify(r));

  // ---- Scheitern: der Ausloeser wirft ----
  // Eine Pruefregel nur fuer DIESES Konto (andere Durchgaenge merken nichts),
  // die den Protokolleintrag des Ausloesers ablehnt.
  if (!OHNE) {
    z = await zustand();
    if (z.freigaben !== 3 || z.vbg !== true || z.aktiv !== true) throw new Error(`vor Scheitern: ${JSON.stringify(z)}`);
    psql(`alter table public.cycle_access_log add constraint zz_ath_yrj_probe check (player_id <> '${id}' or action <> 'auto_revoke_deactivated') not valid`);
    try {
      for (const weg of ["toggleActive", "setPlayerActiveAsAT"]) {
        roh = null;
        r = await aktivSchalten(zugriffe(weg, false));
        z = await zustand();
        console.log(`           ${weg}: profilSetzen -> status ${roh?.status}, code ${roh?.error?.code}, message „${roh?.error?.message}“`);
        console.log(`           ${weg}: Aktion -> ${JSON.stringify(r)}`);
        pruef(`${weg}, Ausloeser wirft: Aktion meldet ok:false`, r.ok === false, JSON.stringify(r));
        pruef(`${weg}, Ausloeser wirft: Meldung „Nicht gespeichert“ mit dem Satz des Ausloesers`, /^Nicht gespeichert\./.test(r.message) && r.message.includes("Freigaben nicht beendet, Konto nicht deaktiviert"), r.message);
        pruef(`${weg}, Ausloeser wirft: Profil aktiv, Anmeldung wieder frei, Freigaben und VBG stehen`, z.aktiv === true && !z.gebannt && z.freigaben === 3 && z.vbg === true, JSON.stringify(z));
      }
    } finally {
      psql("alter table public.cycle_access_log drop constraint if exists zz_ath_yrj_probe");
    }
  }
} catch (e) {
  fail++;
  console.log(`!!! PROBE  ${e.message}`);
} finally {
  if (OHNE) psql("alter table public.profiles enable trigger cycle_freigaben_deaktiviert");
  if (id) {
    const d = await admin.auth.admin.deleteUser(id);
    console.log(d.error ? `!!! Wegwerfkonto nicht geloescht: ${d.error.message}` : "           Wegwerfkonto geloescht");
    if (d.error) fail++;
  }
  const andereNachher = psql("select count(*) || '|' || coalesce(md5(string_agg(id::text, ',' order by id)), '') from cycle_access_grants");
  pruef("Freigaben aller anderen Konten unveraendert (Zahl und Kennungen)", andereNachher === andereVorher, `${andereVorher} -> ${andereNachher}`);
  const rest = psql("select (select count(*) from pg_constraint where conname = 'zz_ath_yrj_probe')::text || '|' || (select tgenabled::text from pg_trigger where tgname = 'cycle_freigaben_deaktiviert')");
  pruef("aufgeraeumt: keine Probe-Pruefregel, Ausloeser eingeschaltet", rest === "0|O", rest);
}
console.log(fail === 0 ? `OK – ${n} Proben` : `${fail} von ${n} Proben schlagen fehl`);
process.exit(fail === 0 ? 0 : 1);
