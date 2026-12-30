// Was rpc are_friends in Randfaellen antwortet (lokal, nur Status/Code/Wert).
// Aufruf: scripts/stack-env.sh node rpc-antworten.mjs
const url = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
if (!/^http:\/\/(127\.0\.0\.1|localhost):/.test(url ?? "")) { console.error("nur lokal"); process.exit(2); }
const anon = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
const dienst = process.env.SUPABASE_SERVICE_ROLE_KEY;
const ruf = async (wer, schluessel, body) => {
  const r = await fetch(`${url}/rest/v1/rpc/are_friends`, {
    method: "POST",
    headers: { apikey: schluessel, Authorization: `Bearer ${schluessel}`, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  const t = await r.text();
  let code = "";
  try { const j = JSON.parse(t); code = typeof j === "object" && j ? j.code ?? JSON.stringify(j) : JSON.stringify(j); } catch { code = t.slice(0, 60); }
  console.log(`${wer.padEnd(40)} ${r.status} ${code}`);
};
const a = "00000000-0000-0000-0000-00000000000a";
const b = "00000000-0000-0000-0000-00000000000b";
await ruf("anon, gueltige Kennungen", anon, { p1: a, p2: b });
await ruf("service_role, gueltige (uid null)", dienst, { p1: a, p2: b });
await ruf("service_role, ungueltige Kennung", dienst, { p1: "x", p2: b });
await ruf("service_role, p1 null", dienst, { p1: null, p2: b });
await ruf("service_role, Argument fehlt", dienst, { p1: a });
await ruf("service_role, falscher Argumentname", dienst, { friend: a, me: b });
