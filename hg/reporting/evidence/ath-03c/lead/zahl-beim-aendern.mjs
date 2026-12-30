// Lead ath-03c: liefert PostgREST bei PATCH mit count=exact eine Anzahl? Nur lokal; schreibt einen Wert auf sich selbst.
const W = "/Users/lukaslue/orca/workspaces/athlenergy/ath-03c-meldungen";
const { createClient } = await import(`${W}/node_modules/@supabase/supabase-js/dist/index.mjs`).catch(() => import(`${W}/node_modules/@supabase/supabase-js/dist/module/index.js`));
const url = process.env.NEXT_PUBLIC_SUPABASE_URL; if (!/^http:\/\/(localhost|127\.0\.0\.1):/.test(url)) throw new Error("nur lokal");
const db = createClient(url, process.env.SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });
const { data: [p] } = await db.from("profiles").select("id, username").eq("role", "player").limit(1);
const a = await db.from("profiles").update({ username: p.username }, { count: "exact" }).eq("id", p.id).eq("role", "player");
const b = await db.from("profiles").update({ username: p.username }, { count: "exact" }).eq("id", p.id).eq("role", "physio");
const c = await db.from("profiles").update({ username: p.username }).eq("id", p.id);
const d = await db.from("vbg_consents").update({ status: "granted" }, { count: "exact" }).eq("id", "00000000-0000-4000-8000-000000000000").eq("status", "pending");
console.log("trifft:", a.count, a.error?.code ?? "", "| Bedingung passt nicht:", b.count, "| ohne count:", c.count, "| vbg_consents ohne Zeile:", d.count, d.error?.code ?? "");
process.exit(a.count === 1 && b.count === 0 && d.count === 0 ? 0 : 1);
