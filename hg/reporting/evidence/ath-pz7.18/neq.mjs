// Wertet PostgREST note=neq.'' wie SQL note <> '' aus? Zwei eigene Zeilen anlegen, lesen, wieder entfernen.
import { createRequire } from "node:module";
const { createClient } = createRequire(process.argv[2]+"/package.json")("@supabase/supabase-js");
const sb = createClient(process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });
const { data: s, error: e0 } = await sb.from("training_exercises").select("id, training_days!inner(training_plans!inner(player_id))").limit(2);
if (e0) throw e0;
const zeilen = s.map((x, i) => ({ training_exercise_id: x.id, player_id: x.training_days.training_plans.player_id, log_date: "2001-01-01", note: i ? "x" : "" }));
const { data: neu, error: e1 } = await sb.from("training_notes").insert(zeilen).select("id, note"); if (e1) throw e1;
const ids = neu.map((n) => n.id);
try {
  const { data, error } = await sb.from("training_notes").select("id").in("id", ids).neq("note", ""); if (error) throw error;
  const { count } = await sb.from("training_notes").select("id", { count: "exact", head: true }).in("id", ids).neq("note", "");
  const soll = neu.find((n) => n.note === "x").id;
  console.log("angelegt", neu.length, "| gelesen", data.length, "| gezaehlt", count, "|", data.length === 1 && data[0].id === soll && count === 1 ? "OK: nur die Notiz mit Text" : "FALSCH");
} finally { const { count } = await sb.from("training_notes").delete({ count: "exact" }).in("id", ids); console.log("entfernt", count); }
