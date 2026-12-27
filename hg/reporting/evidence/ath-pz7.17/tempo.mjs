import { createRequire } from "node:module"; import { readFileSync, writeFileSync } from "node:fs";
const W="/Users/lukaslue/orca/workspaces/athlenergy/ath-pz717-geraet"; const req=createRequire(W+"/package.json");
const { createClient }=req("@supabase/supabase-js"); const { transform }=req("sucrase");
const lade=n=>{ writeFileSync(`${S}/${n}.cjs`,transform(readFileSync(`${S}/${n}.ts`,"utf8"),{transforms:["typescript","imports"]}).code); return req(`${S}/${n}.cjs`); };
const S="/private/tmp/claude-501/s/567064107387/scratchpad";
const alt=lade("selectIn-alt"), neu=lade("selectIn-neu"); const mail=lade("username").loginToEmail;
const u=process.env.NEXT_PUBLIC_SUPABASE_URL; if(!/127\.0\.0\.1|localhost/.test(u)) process.exit(1);
const k=JSON.parse(readFileSync(W+"/.lokal/konten.json","utf8"));
let verz=0, n=0;
const sb=createClient(u,process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,{auth:{persistSession:false},global:{fetch:async(...a)=>{n++; if(verz) await new Promise(r=>setTimeout(r,verz)); return fetch(...a);}}});
const {error}=await sb.auth.signInWithPassword({email:mail(k.rollen.athletic_trainer),password:k.passwort}); if(error){console.log("Anmeldung",error.message);process.exit(1);}
const {data:t}=await sb.from("teams").select("id").eq("name","1. Mannschaft").single();
const ids=(await sb.from("profiles").select("id").eq("team_id",t.id).eq("role","player")).data.map(x=>x.id);
const keys=[...new Set((await sb.from("load_entries").select("parameter_key").limit(1000)).data.map(x=>x.parameter_key))];
const lauf=async m=>{const c=n;const a=performance.now();const r=await m.selectInBetween(sb,"load_entries","player_id, entry_date, parameter_key, value, is_match, duration_min","player_id",ids,"entry_date","2026-10-05","2026-12-27",{column:"parameter_key",values:keys},["entry_date","player_id","parameter_key","session_no"]);return [performance.now()-a,r.length,n-c];};
const med=x=>x.slice().sort((a,b)=>a-b)[x.length>>1];
for(verz of [0,30]){ await lauf(alt);await lauf(neu); const A=[],N=[];let x,y; for(let i=0;i<25;i++){x=await lauf(alt);A.push(x[0]);y=await lauf(neu);N.push(y[0]);}
 console.log(`Zusatzweg ${verz} ms: alt median ${med(A).toFixed(0)} ms (${x[1]} Zeilen, ${x[2]} Anfragen) | neu ${med(N).toFixed(0)} ms (${y[1]} Zeilen, ${y[2]} Anfragen)`);
}
const klein=async m=>{const a=performance.now();const c=n;const r=await m.selectInBetween(sb,"load_entries","player_id, entry_date, parameter_key, value","player_id",ids,"entry_date","2026-12-21","2026-12-27",{column:"parameter_key",values:keys},["entry_date","player_id","parameter_key","session_no"]);return [performance.now()-a,r.length,n-c];};
{const A=[],N=[];let x,y;for(let i=0;i<25;i++){x=await klein(alt);A.push(x[0]);y=await klein(neu);N.push(y[0]);} console.log(`klein, ${verz} ms: alt ${med(A).toFixed(0)} ms (${x[1]} Zeilen, ${x[2]} Anfragen) | neu ${med(N).toFixed(0)} ms (${y[2]} Anfragen)`);}
await sb.auth.signOut();
