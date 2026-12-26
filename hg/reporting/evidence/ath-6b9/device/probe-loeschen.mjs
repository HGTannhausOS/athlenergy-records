// Lead, ath-6b9: Startdaten fuer den Geraetecheck. Nur lokaler Stack.
// Aufruf: scripts/stack-env.sh node probe-loeschen.mjs <worktree> anlegen|stand|aufraeumen
import { createRequire } from "node:module"; import { randomBytes } from "node:crypto";
const [wt, was] = process.argv.slice(2);
const { createClient } = createRequire(`${wt}/package.json`)("@supabase/supabase-js");
const url = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
if (!/^http:\/\/(127\.0\.0\.1|localhost):55321$/.test(url ?? "")) { console.error("nicht lokal, Abbruch"); process.exit(2); }
const db = createClient(url, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });
const ok = (r, wo) => { if (r.error) { console.error(wo, r.error.message); process.exit(1); } return r.data; };
const DATUM = "2031-01-01", VEREIN = "Löschprobe", PRAEFIX = "loeschprobe_";
async function konto(username, name, role, team_id) {
  const d = ok(await db.auth.admin.createUser({ email: `${username}@probe.invalid`, password: randomBytes(18).toString("base64url"), email_confirm: true, user_metadata: { name, username } }), username);
  ok(await db.from("profiles").update({ role, team_id }).eq("id", d.user.id), `${username} Profil`);
  return d.user.id;
}
async function stand() {
  const v = ok(await db.from("clubs").select("id,name").eq("name", VEREIN), "clubs");
  const t = v.length ? ok(await db.from("teams").select("name").eq("club_id", v[0].id).order("name"), "teams") : [];
  const p = ok(await db.from("profiles").select("name,role,team_id").like("username", `${PRAEFIX}%`).order("name"), "profiles");
  const m = ok(await db.from("match_days").select("id").eq("date", DATUM), "match_days");
  const alle = await db.from("profiles").select("id", { count: "exact", head: true });
  console.log(JSON.stringify({ vereine: v.length, mannschaften: t.map((x) => x.name), konten: p.map((x) => `${x.name} (${x.role}, ${x.team_id ? "mit" : "ohne"} Mannschaft)`), sperrzeilen: m.length, profile_gesamt: alle.count }, null, 1));
}
if (was === "anlegen") {
  if (ok(await db.from("clubs").select("id").eq("name", VEREIN), "clubs").length) { console.error("schon angelegt"); process.exit(1); }
  const fremd = ok(await db.from("teams").select("id").order("name").limit(1), "teams")[0].id;
  const c = ok(await db.from("clubs").insert({ name: VEREIN }).select("id").single(), "club").id;
  const team = async (name) => ok(await db.from("teams").insert({ club_id: c, name, sports: [] }).select("id").single(), name).id;
  const a = await team("Probe A"), b = await team("Probe B");
  await konto(`${PRAEFIX}a1`, "Probe A1", "player", a);
  const a2 = await konto(`${PRAEFIX}a2`, "Probe A2", "player", a);
  await konto(`${PRAEFIX}b1`, "Probe B1", "player", b);
  await konto(`${PRAEFIX}bt`, "Probe Trainer", "trainer", b);
  const ph = await konto(`${PRAEFIX}ph`, "Probe Physio", "physio", null);
  ok(await db.from("match_days").insert([{ team_id: a, date: DATUM, created_by: a2 }, { team_id: fremd, date: DATUM, created_by: ph }]), "match_days");
} else if (was === "aufraeumen") {
  ok(await db.from("match_days").delete().eq("date", DATUM), "match_days");
  for (const p of ok(await db.from("profiles").select("id").like("username", `${PRAEFIX}%`), "profiles")) ok(await db.auth.admin.deleteUser(p.id), "Konto");
  ok(await db.from("clubs").delete().eq("name", VEREIN), "club");
}
await stand();
