// Typprobe ath-3uw backend: Passt der Nutzer-Client der Seiten zur Hilfe?
import { createClient, createAdminClient } from "@/lib/supabase/server";
import { ansichtProtokollieren } from "@/lib/akteProtokoll";
import type { BriefingResult } from "@/lib/briefing/types";

export async function seite(meId: string, playerId: string, injuryId: string) {
  const supabase = createClient();
  const a = await ansichtProtokollieren(supabase, { ort: "physio/akte", actorId: meId, playerId });
  const b = await ansichtProtokollieren(supabase, { ort: "admin/verletzung", actorId: meId, playerId, injuryId });
  const c = await ansichtProtokollieren(createAdminClient(), { ort: "kurzakte", actorId: meId, playerId });
  const d = await ansichtProtokollieren(createAdminClient, { ort: "admin/akte", actorId: meId, playerId });
  return [a.protokolliert, b.protokolliert, c.protokolliert, d.protokolliert];
}

export function anzeige(r: BriefingResult): string | null {
  if (r.ok && r.hinweis) return r.message; // message ist hier string
  return null;
}
