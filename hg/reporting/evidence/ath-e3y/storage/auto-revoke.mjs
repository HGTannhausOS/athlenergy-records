// Zaehlt cycle_access_log nach Aktion (nur Zahlen), lokaler Stack, Dienstzugang.
// Aufruf: scripts/stack-env.sh node <dieser Pfad>
const BASIS = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
const SERVICE = process.env.SUPABASE_SERVICE_ROLE_KEY;
if (!/^http:\/\/(127\.0\.0\.1|localhost)[:/]/.test(BASIS ?? "")) { console.error("nicht lokal"); process.exit(2); }
const h = { apikey: SERVICE, Authorization: `Bearer ${SERVICE}`, Prefer: "count=exact", Range: "0-0" };
for (const a of ["grant", "revoke", "auto_revoke"]) {
  const r = await fetch(`${BASIS}/rest/v1/cycle_access_log?select=id&action=eq.${a}`, { headers: h });
  console.log(`${a}: ${r.headers.get("content-range")}`);
}
const g = await fetch(`${BASIS}/rest/v1/cycle_access_grants?select=id`, { headers: h });
console.log(`cycle_access_grants: ${g.headers.get("content-range")}`);
