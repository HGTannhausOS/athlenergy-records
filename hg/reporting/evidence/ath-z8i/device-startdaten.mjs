// Startdaten fuer den Geraetedurchgang ath-z8i (nur lokaler Stack, nur Demodaten).
//   node start-z8i.mjs start|zurueck <sicherung.json> <links.json>
import { createClient } from "@supabase/supabase-js";
import { randomBytes } from "node:crypto";
import { readFileSync, writeFileSync, existsSync } from "node:fs";
if(!/^http:\/\/(127\.0\.0\.1|localhost):/.test(process.env.NEXT_PUBLIC_SUPABASE_URL??"")) throw new Error("nur lokal");
const db=createClient(process.env.NEXT_PUBLIC_SUPABASE_URL,process.env.SUPABASE_SERVICE_ROLE_KEY,{auth:{persistSession:false}});
const [,,was,sich,links]=process.argv; const ok=async(q,t)=>{const r=await q;if(r.error)throw new Error(`${t}: ${r.error.message}`);return r.data};
const N={finn:"demo_finn.ott17",jost:"demo_jost.boehm16",til:"demo_til.beck19",noah:"demo_noah.vogel18",tim:"demo_tim.kern30"};
if(was==="start"){
  if(existsSync(sich)) throw new Error("Sicherung gibt es schon, erst zurueck");
  const pl=await ok(db.from("profiles").select("id,username,name,birthdate,team_id").in("username",Object.values(N)),"spieler"); if(pl.length!==5) throw new Error("Spieler fehlen");
  const P=Object.fromEntries(Object.entries(N).map(([k,u])=>[k,pl.find(p=>p.username===u)])); const ids=pl.map(p=>p.id); const team=P.finn.team_id;
  if(!pl.every(p=>p.team_id===team)) throw new Error("nicht eine Mannschaft");
  if((await ok(db.from("vbg_consents").select("id").in("player_id",ids),"vorher")).length) throw new Error("es gibt schon Einwilligungen");
  const club=(await ok(db.from("teams").select("club_id").eq("id",team),"team"))[0].club_id;
  const tr=(await ok(db.from("profiles").select("id,team_id").eq("username","testertrainer"),"trainer"))[0];
  const einst=await ok(db.from("vbg_controller_settings").select("*").eq("club_id",club),"einstellungen");
  writeFileSync(sich,JSON.stringify({ids,club,tr,einst}));
  await ok(db.from("profiles").update({team_id:team}).eq("id",tr.id),"trainer in die U19");
  await ok(db.from("vbg_controller_settings").upsert({club_id:club,controller_name:"Testverein (Demo)",controller_address:"Musterweg 1, 00000 Musterstadt",controller_contact:"demo@example.invalid",dpo_contact:"Kein Datenschutzbeauftragter benannt (Demo)",processors:"Demo-Hosting",third_country:null,retention:"Demo: zwei Jahre",transmission_route:"Demo: Upload im Portal",supervisory_authority:"Demo-Behoerde"}),"pflichtangaben");
  const t=()=>randomBytes(32).toString("hex"); const spaeter=new Date(Date.now()+30*864e5).toISOString();
  const z=(p,o)=>({player_id:p.id,scope:"self",status:"granted",token:t(),revoke_token:t(),token_expires_at:spaeter,granted_at:null,signer_name:null,signer_relation:null,revoked_at:null,revoked_by:null,created_at:null,...o});
  const selbst=(p,an,am,o={})=>z(p,{created_at:an,granted_at:am,signer_name:p.name,signer_relation:"selbst",...o});
  const R={
    finn:selbst(P.finn,"2026-03-01T10:00:00Z","2026-03-10T10:00:00Z"),
    jost:selbst(P.jost,"2026-10-01T10:00:00Z","2026-10-02T10:00:00Z"),
    til_alt:selbst(P.til,"2026-11-16T10:00:00Z","2026-11-17T10:00:00Z",{status:"revoked",revoked_at:"2026-12-01T10:00:00Z",revoked_by:"self"}),
    til_neu:selbst(P.til,"2026-12-05T10:00:00Z","2026-12-06T10:00:00Z"),
    noah_erteilt:selbst(P.noah,"2026-10-01T10:00:00Z","2026-10-02T10:00:00Z"),
    noah_offen:z(P.noah,{status:"pending",created_at:"2026-11-20T10:00:00Z"}),
    noah_verein:z(P.noah,{status:"revoked",token:`revoked:${t()}`,revoke_token:null,created_at:"2026-12-01T10:00:00Z",revoked_at:"2026-12-01T10:00:00Z",revoked_by:"club"}),
    tim:z(P.tim,{scope:"guardian",created_at:"2026-08-01T10:00:00Z",granted_at:"2026-08-02T10:00:00Z",signer_name:"Demo Elternteil Eins",signer_relation:"mutter",guardian2_name:"Demo Elternteil Zwei",guardian2_relation:"vater",guardian2_at:"2026-08-02T11:00:00Z"}),
  };
  for(const r of Object.values(R)) await ok(db.from("vbg_consents").insert(r),"einwilligung");
  writeFileSync(links,JSON.stringify(Object.fromEntries(["til_alt","noah_erteilt","noah_offen"].map(k=>[k,`http://localhost:3121/einwilligung/${R[k].token}`])),null,2)+"\n");
  console.log("Zeilen",Object.keys(R).length,"| Einstellungen vorher",einst.length,"| Mannschaft",team);
  for(const p of pl) console.log(p.name,p.birthdate,p.id);
  const tx=await db.from("vbg_consent_texts").select("*"); console.log("Texte",tx.error?.message??tx.data.map(x=>({v:x.version,aktiv:x.active??x.is_active,von:x.created_at})));
}else if(was==="zurueck"){
  const s=JSON.parse(readFileSync(sich,"utf8"));
  await ok(db.from("vbg_consents").delete().in("player_id",s.ids),"einwilligungen");
  await ok(db.from("profiles").update({team_id:s.tr.team_id}).eq("id",s.tr.id),"trainer");
  await ok(db.from("vbg_controller_settings").delete().eq("club_id",s.club),"einstellungen"); if(s.einst.length) await ok(db.from("vbg_controller_settings").insert(s.einst),"einstellungen zurueck");
  const n=(await ok(db.from("vbg_consents").select("id"),"rest")).length; const e=(await ok(db.from("vbg_controller_settings").select("club_id"),"rest")).length; console.log("Einwilligungen",n,"Einstellungen",e,"vorher",s.einst.length);
}
