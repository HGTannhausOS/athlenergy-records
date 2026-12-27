// Konten-Probe nach 0155 (Planpruefung F8): Anlegen, Anmelden, Passwort
// aendern, erneut anmelden, Loeschen – ueber die Auth-API wie die App, dazu
// anon ohne Sitzung (muss 42501 bekommen, nicht eine leere Liste).
// Aufruf: scripts/stack-env.sh node <diese Datei>
// Passwoerter zufaellig, nie ausgegeben. Schluessel nur aus der Umgebung.
import { createRequire } from "node:module";
import { randomBytes } from "node:crypto";
const require = createRequire("/Users/lukaslue/orca/workspaces/athlenergy/ath-pz717/package.json");
const { createClient } = require("@supabase/supabase-js");

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const anonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
const service = process.env.SUPABASE_SERVICE_ROLE_KEY;
if (!url || !anonKey || !service) { console.error("Umgebung fehlt (stack-env.sh)"); process.exit(2); }
if (!/^http:\/\/(127\.0\.0\.1|localhost):/.test(url)) { console.error("nicht lokal"); process.exit(2); }

const opt = { auth: { persistSession: false, autoRefreshToken: false } };
const admin = createClient(url, service, opt);
let fail = 0;
const z = (ok, text) => { if (!ok) fail++; console.log(`${ok ? "ok  " : "FAIL"} ${text}`); };
const pw = () => randomBytes(18).toString("base64url");

const email = `probe-pz717-${randomBytes(4).toString("hex")}@example.invalid`;
const p1 = pw(), p2 = pw(), p3 = pw();

const { data: neu, error: e1 } = await admin.auth.admin.createUser({ email, password: p1, email_confirm: true });
z(!e1 && neu?.user?.id, `Konto anlegen (Admin-API)${e1 ? `: ${e1.message}` : ""}`);
const id = neu?.user?.id;
const { data: prof } = await admin.from("profiles").select("id, role").eq("id", id);
z(prof?.length === 1, `Profil durch handle_new_user angelegt (Rolle ${prof?.[0]?.role ?? "–"})`);

const nutzer = createClient(url, anonKey, opt);
const { error: e2 } = await nutzer.auth.signInWithPassword({ email, password: p1 });
z(!e2, `Anmelden mit Passwort 1${e2 ? `: ${e2.message}` : ""}`);
const { data: eigen, error: e3 } = await nutzer.from("profiles").select("id").eq("id", id);
z(!e3 && eigen?.length === 1, `angemeldet: eigenes Profil lesen${e3 ? `: ${e3.code} ${e3.message}` : ""}`);

const { error: e4 } = await nutzer.auth.updateUser({ password: p2 });
z(!e4, `Passwort selbst aendern (wie /change-password)${e4 ? `: ${e4.message}` : ""}`);
const n2 = createClient(url, anonKey, opt);
const { error: e5 } = await n2.auth.signInWithPassword({ email, password: p2 });
z(!e5, `Anmelden mit Passwort 2${e5 ? `: ${e5.message}` : ""}`);

const { error: e6 } = await admin.auth.admin.updateUserById(id, { password: p3 });
z(!e6, `Passwort durch Admin setzen${e6 ? `: ${e6.message}` : ""}`);
const n3 = createClient(url, anonKey, opt);
const { error: e7 } = await n3.auth.signInWithPassword({ email, password: p3 });
z(!e7, `Anmelden mit Passwort 3${e7 ? `: ${e7.message}` : ""}`);
const { error: e7b } = await n3.auth.signInWithPassword({ email, password: p1 });
z(!!e7b, "altes Passwort 1 geht nicht mehr");

const ohne = createClient(url, anonKey, opt);
for (const t of ["profiles", "wellness_entries", "topup_runs", "pain_reports"]) {
  const { data, error } = await ohne.from(t).select("id").limit(1);
  z(error?.code === "42501", `anon liest ${t}: ${error ? `${error.code}` : `kein Fehler, ${data?.length} Zeilen`}`);
}
const { error: e8 } = await ohne.rpc("lesbare_spieler");
z(e8?.code === "42501", `anon ruft lesbare_spieler(): ${e8 ? e8.code : "kein Fehler"}`);
const { error: e8b } = await ohne.rpc("vbg_purge_consent_proof");
z(e8b?.code === "42501", `anon ruft vbg_purge_consent_proof(): ${e8b ? e8b.code : "kein Fehler"}`);

// Tokenseiten laufen mit dem Dienstschluessel (createAdminClient): weiter lesbar.
const { error: e9 } = await admin.from("vbg_consents").select("id").limit(1);
z(!e9, `Dienstschluessel liest vbg_consents${e9 ? `: ${e9.code}` : ""}`);

const { error: e10 } = await admin.auth.admin.deleteUser(id);
z(!e10, `Konto loeschen (Admin-API)${e10 ? `: ${e10.message}` : ""}`);
const { data: weg } = await admin.from("profiles").select("id").eq("id", id);
z(weg?.length === 0, `Profil nach dem Loeschen weg (${weg?.length ?? "?"} Zeilen)`);

console.log(fail === 0 ? "GRUEN" : `ROT: ${fail}`);
process.exit(fail === 0 ? 0 : 1);
