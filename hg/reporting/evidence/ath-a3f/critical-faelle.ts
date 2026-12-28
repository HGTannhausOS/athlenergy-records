// Jeder Fall schreibt etwas, das 0166 nicht erlaubt. Gemeldet werden muesste jeder.
import { TAB } from "./konst";
const supabase = createClient();

// F1: Builder in einer Variablen
const q = supabase.from("injuries");
await q.delete().eq("id", i);

// F2: zweite Variable gleichen Namens (erste Definition hat created_by)
async function a() {
  const payload = { injury_id: i, created_by: me.id };
  await supabase.from("injury_phases").insert(payload);
}
async function b() {
  const payload = { injury_id: i };
  await supabase.from("rehab_goals").insert(payload);
}

// F3: patch per Zuweisung gefuellt
async function c() {
  const patch: Record<string, unknown> = {};
  patch.text = "neu";
  await supabase.from("injury_notes").update(patch).eq("id", n);
}

// F4: Tabellenname aus einem anderen Modul (diese Datei nennt sonst keine Tabelle in Anfuehrung? doch: oben)
await supabase.from(TAB).delete().eq("id", i);

// F5: Template-Literal mit Ausdruck
await supabase.from(`${"pain_" + "reports"}`).delete();

// F6: as const
await supabase.from("anamnesis_records" as const).delete().eq("id", i);
