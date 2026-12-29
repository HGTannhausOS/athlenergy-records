// Zeigt den Stand der Freigaben auf dem lokalen Stack (nur Zaehlung je Spieler, Kategorie, Mitarbeiter-Kurzkennung).
import { createRequire } from "node:module";
const WT = "/Users/lukaslue/orca/workspaces/athlenergy/ath-e3y-freigaben-zuruecknehmen";
const require = createRequire(WT + "/package.json");
const { createClient } = require("@supabase/supabase-js");
const db = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });
const g = await db.from("cycle_access_grants").select("*");
console.log("Spalten:", g.data?.[0] ? Object.keys(g.data[0]).join(",") : g.error);
for (const r of g.data ?? []) console.log(r.player_id.slice(0, 8), r.staff_id.slice(0, 8), r.category);
const v = await db.from("cycle_settings").select("player_id,vbg_export_ok").eq("vbg_export_ok", true);
for (const r of v.data ?? []) console.log("vbg", r.player_id.slice(0, 8), r.vbg_export_ok);
