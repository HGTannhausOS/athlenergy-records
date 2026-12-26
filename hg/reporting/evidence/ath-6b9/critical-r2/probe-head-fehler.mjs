// Nur lesend: Was liefert supabase-js bei einer head-Zaehlung, die PostgREST
// ablehnt (falscher Name im Join-Hinweis), und was bei der Abfrage aus
// deleteClub? Keine Schreibzugriffe, keine Namen, keine Schluessel.
import { createRequire } from "node:module";
const require = createRequire("/Users/lukaslue/orca/workspaces/athlenergy/ath-6b9-r2/package.json");
const { createClient } = require("@supabase/supabase-js");

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
if (!url || !/^http:\/\/(127\.0\.0\.1|localhost)/.test(url)) {
  console.error("kein lokaler Stack");
  process.exit(2);
}
const admin = createClient(url, key, { auth: { persistSession: false } });

const { data: club } = await admin.from("clubs").select("id").limit(1).maybeSingle();
const id = club?.id ?? "00000000-0000-0000-0000-000000000000";

async function lauf(label, hint) {
  const r = await admin
    .from("profiles")
    .select(`id, ${hint}(club_id)`, { count: "exact", head: true })
    .eq("role", "player")
    .eq("teams.club_id", id);
  console.log(label, JSON.stringify({ status: r.status, count: r.count, error: r.error }));
}
await lauf("richtig  ", "teams!profiles_team_id_fkey!inner");
await lauf("Spalte   ", "teams!team_id!inner");
await lauf("falsch   ", "teams!gibt_es_nicht_fkey!inner");
