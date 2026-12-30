// HTTP-Probe gegen PostgREST (lokal): cycle_can_see per rpc als anon und als
// service_role. Schluessel kommen aus der Umgebung (scripts/stack-env.sh) und
// werden nie ausgegeben.
const url = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
const anon = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
const dienst = process.env.SUPABASE_SERVICE_ROLE_KEY;
if (!url || !anon || !dienst) throw new Error("Umgebung unvollstaendig");
if (!/^http:\/\/(127\.0\.0\.1|localhost):/.test(url)) throw new Error("nicht lokal");
const P = "45c8a7fa-f3c1-488a-887f-fd360e7ff73d";

async function rufe(wer, key, pfad, body) {
  const r = await fetch(`${url}/rest/v1/${pfad}`, {
    method: body ? "POST" : "GET",
    headers: { apikey: key, Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
    body: body ? JSON.stringify(body) : undefined,
  });
  let text = await r.text();
  try { const j = JSON.parse(text); text = JSON.stringify(Array.isArray(j) ? { zeilen: j.length } : { code: j.code ?? null, message: j.message ?? j }); } catch {}
  console.log(`${wer.padEnd(13)} ${pfad.padEnd(42)} HTTP ${r.status} ${text.slice(0, 160)}`);
}

await rufe("anon", anon, "rpc/cycle_can_see", { p_player: P, p_category: "detail" });
await rufe("anon", anon, "cycle_checkins?select=id&limit=5", null);
await rufe("service_role", dienst, "rpc/cycle_can_see", { p_player: P, p_category: "detail" });
await rufe("service_role", dienst, `cycle_checkins?select=id&player_id=eq.${P}`, null);
