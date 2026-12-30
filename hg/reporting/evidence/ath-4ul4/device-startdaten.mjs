// Startdaten fuer den Geraetedurchgang ath-4ul4 (nur lokaler Stack, nur Demodaten).
//   node start-4ul4.mjs start|zurueck <sicherung.json> <konten.json>
import { createClient } from "@supabase/supabase-js";
import { readFileSync, writeFileSync, existsSync } from "node:fs";
const U=process.env.NEXT_PUBLIC_SUPABASE_URL??""; if(!/^http:\/\/(127\.0\.0\.1|localhost):/.test(U)) throw new Error("nur lokal");
const db=createClient(U,process.env.SUPABASE_SERVICE_ROLE_KEY,{auth:{persistSession:false}});
const [,,was,sich,kontenPfad]=process.argv; const ok=async(q,t)=>{const r=await q;if(r.error)throw new Error(`${t}: ${r.error.message}`);return r.data};
const TAB=["cycle_settings","cycle_checkins","cycle_access_grants"];
const tag=(n)=>{const d=new Date(Date.now()-n*864e5);return d.toLocaleDateString("sv-SE",{timeZone:"Europe/Berlin"})};
if(was==="start"){
  if(existsSync(sich)) throw new Error("Sicherung gibt es schon, erst zurueck");
  const konten=JSON.parse(readFileSync(kontenPfad,"utf8"));
  const p1=(await ok(db.from("profiles").select("*").eq("username","testerphysio"),"physio"))[0];
  const frauen=await ok(db.from("profiles").select("id,username,name,team_id,injury_status").eq("gender","female").like("username","demo_%").eq("injury_status","fit").order("username"),"frauen");
  const a=frauen.find(f=>f.username===konten.rollen.athletin); const b=frauen.find(f=>f.id!==a.id&&f.team_id===a.team_id); if(!a||!b) throw new Error("zweite fehlt");
  const ids=[a.id,b.id]; const s={ids,tab:{},neuPhysio:null,neuTeam:[]};
  for(const t of TAB) s.tab[t]=await ok(db.from(t).select("*").in("player_id",ids),t);
  s.symptome=await ok(db.from("cycle_checkin_symptoms").select("*").in("checkin_id",s.tab.cycle_checkins.map(x=>x.id).concat(["00000000-0000-0000-0000-000000000000"])),"symptome");
  s.log=(await ok(db.from("cycle_access_log").select("id").in("player_id",ids),"log")).map(x=>x.id);
  writeFileSync(sich,JSON.stringify(s));
  const {data:nu,error}=await db.auth.admin.createUser({email:"testerphysio2@athletik.local",password:konten.passwort,email_confirm:true,user_metadata:{name:"Lokal Physio Zwei",role:"physio",username:"testerphysio2"}});
  if(error) throw new Error("physio2: "+error.message); s.neuPhysio=nu.user.id; writeFileSync(sich,JSON.stringify(s));
  await ok(db.from("profiles").update({role:"physio",club_id:p1.club_id,consent_accepted_at:new Date().toISOString(),must_change_password:false}).eq("id",s.neuPhysio),"physio2 profil");
  const st=await ok(db.from("staff_teams").select("*").eq("profile_id",p1.id),"staff_teams");
  if(!st.some(x=>x.team_id===a.team_id)){await ok(db.from("staff_teams").insert({profile_id:p1.id,team_id:a.team_id}),"zuordnung 1");s.neuTeam.push([p1.id,a.team_id]);writeFileSync(sich,JSON.stringify(s));}
  await ok(db.from("staff_teams").insert({profile_id:s.neuPhysio,team_id:a.team_id}),"zuordnung 2");
  for(const t of ["cycle_access_grants","cycle_checkins","cycle_settings"]) await ok(db.from(t).delete().in("player_id",ids),t+" leeren");
  const jetzt=new Date().toISOString();
  await ok(db.from("cycle_settings").insert([{player_id:a.id,contraceptive_use:true,contraceptive_type:"Kombinierte_Pille",onboarded_at:jetzt},{player_id:b.id,contraceptive_use:false,contraceptive_type:null,onboarded_at:jetzt}]),"einstellungen");
  const zeilen=[]; for(const start of [95,67,39,11]) for(let i=0;i<4;i++) zeilen.push({player_id:a.id,entry_date:tag(start-i),menstruation:true,bleeding_intensity:2});
  await ok(db.from("cycle_checkins").insert(zeilen),"blutungen");
  await ok(db.from("cycle_access_grants").insert([{player_id:a.id,staff_id:p1.id,category:"insights"},{player_id:b.id,staff_id:p1.id,category:"insights"},{player_id:a.id,staff_id:s.neuPhysio,category:"insights"},{player_id:a.id,staff_id:s.neuPhysio,category:"contraceptive"}]),"freigaben");
  konten.rollen.athlet=b.username; konten.rollen.trainer="testerphysio2"; writeFileSync(kontenPfad,JSON.stringify(konten,null,2)+"\n");
  for(const [n,x] of [["erste",a],["zweite",b]]){const w=await db.from("wellness_entries").select("id",{count:"exact",head:true}).eq("player_id",x.id).gte("entry_date",tag(100));console.log(n,x.username,x.name,x.id,"Wellness 100 Tage:",w.count);}
  console.log("physio zugeordnet neu:",s.neuTeam.length);
}else if(was==="zurueck"){
  const s=JSON.parse(readFileSync(sich,"utf8"));
  for(const t of ["cycle_access_grants","cycle_checkins","cycle_settings"]) await ok(db.from(t).delete().in("player_id",s.ids),t+" leeren");
  for(const t of ["cycle_settings","cycle_checkins","cycle_access_grants"]) if(s.tab[t].length) await ok(db.from(t).insert(s.tab[t]),t+" zurueck");
  if(s.symptome.length) await ok(db.from("cycle_checkin_symptoms").insert(s.symptome),"symptome zurueck");
  const log=await ok(db.from("cycle_access_log").select("id").in("player_id",s.ids),"log"); const neu=log.map(x=>x.id).filter(i=>!s.log.includes(i)); if(neu.length) await ok(db.from("cycle_access_log").delete().in("id",neu),"log neu");
  for(const [u,t] of s.neuTeam) await ok(db.from("staff_teams").delete().eq("profile_id",u).eq("team_id",t),"zuordnung");
  if(s.neuPhysio){await ok(db.from("staff_teams").delete().eq("profile_id",s.neuPhysio),"zuordnung 2");const {error}=await db.auth.admin.deleteUser(s.neuPhysio);if(error)throw new Error("physio2 loeschen: "+error.message);}
  for(const t of TAB){const n=(await ok(db.from(t).select("player_id").in("player_id",s.ids),t)).length;console.log(t,n,"von",s.tab[t].length);}
}
