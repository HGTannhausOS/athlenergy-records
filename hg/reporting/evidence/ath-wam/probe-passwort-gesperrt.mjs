// Probe (ath-wam backend 2, Punkt 4): Was antwortet der Anmeldedienst auf
// auth.updateUser({ password }), wenn das Konto NACH der Anmeldung deaktiviert
// und gesperrt wurde (wie lib/staff/aktivSchalten: erst ban, dann active=false)?
// Gegenprobe: ein aktives Konto aendert sein Passwort mit demselben Aufruf.
// Gegen den LOKALEN Stack. Wegwerfkonten `wam-backend-pw-*@probe.invalid`,
// am Anfang und am Ende geloescht. Gibt nie Token, Passwort, Schluessel oder
// Kennung aus.
//
// Aufruf (aus dem Arbeitsbaum): scripts/stack-env.sh node <dieses Skript> <arbeitsbaum> <kompilierte passwort.js>
import { randomBytes } from "node:crypto";
import { createRequire } from "node:module";
import { join } from "node:path";

const [root, pwJs] = process.argv.slice(2);
const req = createRequire(join(root, "package.json"));
const { createClient } = req("@supabase/supabase-js");
const P = pwJs ? req(pwJs) : null;

const BASIS = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
const ANON = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
const SERVICE = process.env.SUPABASE_SERVICE_ROLE_KEY;
if (!BASIS || !ANON || !SERVICE) { console.error("Umgebung fehlt: nur ueber scripts/stack-env.sh"); process.exit(2); }
const u = new URL(BASIS);
if (u.protocol !== "http:" || !["127.0.0.1", "localhost", "[::1]"].includes(u.hostname)) { console.error("Verweigert: nicht lokal"); process.exit(2); }

const PRAEFIX = "wam-backend-pw-";
const DOMAIN = "@probe.invalid";
const opt = { auth: { persistSession: false, autoRefreshToken: false } };
const dienst = createClient(BASIS, SERVICE, opt);

async function aufraeumen() {
  const { data, error } = await dienst.auth.admin.listUsers({ perPage: 1000 });
  if (error) throw new Error(`listUsers: ${error.message}`);
  const alt = data.users.filter((x) => (x.email ?? "").startsWith(PRAEFIX) && (x.email ?? "").endsWith(DOMAIN));
  for (const x of alt) {
    const { error: e } = await dienst.auth.admin.deleteUser(x.id);
    if (e) throw new Error(`deleteUser: ${e.message}`);
  }
  return alt.length;
}
async function konto(art) {
  const email = `${PRAEFIX}${art}-${randomBytes(4).toString("hex")}${DOMAIN}`;
  const password = randomBytes(24).toString("base64url");
  const { data, error } = await dienst.auth.admin.createUser({ email, password, email_confirm: true, user_metadata: { name: `Probe ${art}` } });
  if (error) throw new Error(`createUser: ${error.message}`);
  const id = data.user.id;
  const r = await dienst.from("profiles").update({ role: "player", must_change_password: false }).eq("id", id);
  if (r.error) throw new Error(`Profil: ${r.error.message}`);
  const nutzer = createClient(BASIS, ANON, opt);
  const { error: ae } = await nutzer.auth.signInWithPassword({ email, password });
  if (ae) throw new Error(`Anmeldung ${art}: ${ae.message}`);
  return { art, id, email, nutzer };
}

// Nur Form und Wortlaut des Fehlers, keine Daten.
const fehlerForm = (e) => e ? JSON.stringify({ name: e.name ?? null, status: e.status ?? null, code: e.code ?? null, message: e.message ?? null }) : "null";

let abw = 0;
const erwarte = (name, ist, soll) => { const ok = ist === soll; if (!ok) abw++; console.log(`${ok ? "ok      " : "!!! FEHL"} ${name}: ${JSON.stringify(ist)}${ok ? "" : ` (erwartet ${JSON.stringify(soll)})`}`); };

console.log(`Reste frueherer Laeufe geloescht: ${await aufraeumen()}`);
try {
  const aktiv = await konto("aktiv");
  const gesperrt = await konto("gesperrt");

  // Nach der Anmeldung deaktivieren, wie lib/staff/aktivSchalten.
  const { error: be } = await dienst.auth.admin.updateUserById(gesperrt.id, { ban_duration: "876000h" });
  if (be) throw new Error(`ban: ${be.message}`);
  const r = await dienst.from("profiles").update({ active: false }).eq("id", gesperrt.id);
  if (r.error) throw new Error(`active=false: ${r.error.message}`);

  // Gegenprobe: aktives Konto aendert sein Passwort.
  const neuA = randomBytes(18).toString("base64url");
  const ra = await aktiv.nutzer.auth.updateUser({ password: neuA });
  console.log(`[aktiv]    updateUser({password}): user ${ra.data?.user ? "da" : "fehlt"}, error ${fehlerForm(ra.error)}`);
  erwarte("aktiv: updateUser ohne Fehler", ra.error === null, true);
  const pruefA = createClient(BASIS, ANON, opt);
  const la = await pruefA.auth.signInWithPassword({ email: aktiv.email, password: neuA });
  erwarte("aktiv: Anmeldung mit dem neuen Passwort", la.error === null, true);

  // Der Fall aus dem Brief.
  const gu = await gesperrt.nutzer.auth.getUser();
  console.log(`[gesperrt] getUser(): user ${gu.data?.user ? "da" : "fehlt"}, error ${fehlerForm(gu.error)}`);
  const neuG = randomBytes(18).toString("base64url");
  const rg = await gesperrt.nutzer.auth.updateUser({ password: neuG });
  console.log(`[gesperrt] updateUser({password}): user ${rg.data?.user ? "da" : "fehlt"}, error ${fehlerForm(rg.error)}`);
  if (P && rg.error) console.log(`[gesperrt] speicherFehler(error) heute: ${JSON.stringify(P.speicherFehler(rg.error))}`);

  // Hat sich das Passwort geaendert? Anmeldung geht wegen der Sperre ohnehin
  // nicht – darum: Sperre kurz aufheben, mit dem NEUEN Passwort anmelden.
  const { error: ue } = await dienst.auth.admin.updateUserById(gesperrt.id, { ban_duration: "none" });
  if (ue) throw new Error(`unban: ${ue.message}`);
  const pruefG = createClient(BASIS, ANON, opt);
  const lg = await pruefG.auth.signInWithPassword({ email: gesperrt.email, password: neuG });
  console.log(`[gesperrt] nach Aufheben der Sperre: Anmeldung mit dem NEUEN Passwort ${lg.error ? `abgelehnt ${fehlerForm(lg.error)}` : "geht"}`);
} finally {
  console.log(`\nWegwerfkonten geloescht: ${await aufraeumen()}`);
}
console.log(abw ? `ROT – ${abw} Abweichungen` : "OK – Gegenprobe wie erwartet");
process.exit(abw ? 1 : 0);
