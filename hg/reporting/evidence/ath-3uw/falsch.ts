// Typprobe ath-3uw backend: Diese Aufrufe MUESSEN abgelehnt werden.
import { createClient } from "@/lib/supabase/server";
import { ansichtProtokollieren } from "@/lib/akteProtokoll";
import type { BriefingResult } from "@/lib/briefing/types";

export async function falsch(meId: string, playerId: string) {
  const supabase = createClient();
  // 1: Verletzung ohne Kennung
  await ansichtProtokollieren(supabase, { ort: "physio/verletzung", actorId: meId, playerId });
  // 2: freier Ort
  await ansichtProtokollieren(supabase, { ort: "irgendwo", actorId: meId, playerId });
  // 3: Ergebnis als boolean benutzt
  const x: boolean = await ansichtProtokollieren(supabase, { ort: "admin/akte", actorId: meId, playerId });
  return x;
}

// 4: hinweis ohne message
export const r: BriefingResult = { ok: true, data: null as never, hinweis: true };
