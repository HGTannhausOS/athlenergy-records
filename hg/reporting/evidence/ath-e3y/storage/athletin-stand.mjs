// Fingerabdruck des Demo-Kontos `athletin` (storage ath-e3y, Durchgang 2).
// Vorher und nachher laufen lassen, die Ausgaben vergleichen. Gibt NUR Zahlen,
// Status und Pruefsummen aus, nie Inhalte, nie das Passwort: Aus
// .lokal/konten.json liest es nur rollen.athletin (den Benutzernamen).
// Aufruf: scripts/stack-env.sh node <dieser Pfad> <worktree>
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { join, resolve } from "node:path";

const root = resolve(process.argv[2] ?? ".");
const BASIS = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
const SERVICE = process.env.SUPABASE_SERVICE_ROLE_KEY;
if (!/^http:\/\/(127\.0\.0\.1|localhost)[:/]/.test(BASIS ?? "")) { console.error("nicht lokal"); process.exit(2); }
const benutzer = JSON.parse(readFileSync(join(root, ".lokal/konten.json"), "utf8")).rollen?.athletin;
if (!benutzer) { console.error("rollen.athletin fehlt"); process.exit(2); }
const h = { apikey: SERVICE, Authorization: `Bearer ${SERVICE}` };
async function get(pfad) {
  const r = await fetch(`${BASIS}${pfad}`, { headers: h });
  if (r.status !== 200) throw new Error(`${pfad.split("?")[0]} → ${r.status}`);
  return r.json();
}
const summe = (x) => createHash("sha256").update(JSON.stringify(x)).digest("hex").slice(0, 16);
const profile = await get(`/rest/v1/profiles?select=*&username=eq.${encodeURIComponent(benutzer)}`);
if (profile.length !== 1) { console.error(`Profil: ${profile.length} Zeilen statt 1`); process.exit(2); }
const id = profile[0].id;
const teile = {
  profiles: profile,
  cycle_access_grants: await get(`/rest/v1/cycle_access_grants?select=*&player_id=eq.${id}&order=id`),
  cycle_settings: await get(`/rest/v1/cycle_settings?select=*&player_id=eq.${id}`),
  cycle_access_log: await get(`/rest/v1/cycle_access_log?select=*&player_id=eq.${id}&order=id`),
};
const u = await get(`/auth/v1/admin/users/${id}`);
const nutzer = u.user ?? u;
teile.auth = { banned_until: nutzer.banned_until ?? null, updated_at: nutzer.updated_at ?? null, last_sign_in_at: nutzer.last_sign_in_at ?? null };
const heute = new Intl.DateTimeFormat("en-CA", { timeZone: "Europe/Berlin", year: "numeric", month: "2-digit", day: "2-digit" }).format(new Date());
console.log(`abgelaufen: ${profile[0].access_until != null && profile[0].access_until < heute}, aktiv: ${profile[0].active}`);
console.log(`Freigaben: ${teile.cycle_access_grants.length}, VBG an: ${teile.cycle_settings[0]?.vbg_export_ok === true}, Protokollzeilen: ${teile.cycle_access_log.length}`);
for (const [k, v] of Object.entries(teile)) console.log(`${k}: ${Array.isArray(v) ? `${v.length} Zeilen` : "Felder"}, sha256 ${summe(v)}`);
console.log(`gesamt sha256 ${summe(teile)}`);
