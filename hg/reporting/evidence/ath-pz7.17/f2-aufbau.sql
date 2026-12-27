-- F2 (critical ath-pz7.17): Ausgangsstand, in dem authenticated je eine
-- Funktion, eine Tabelle, eine Spalte und eine Sequenz NUR ueber PUBLIC
-- erreicht, dazu ohne Standardrecht auf neue Funktionen. Laeuft nach dem
-- Rueckweg 0155 (Stand vor 0155) in der zurueckgerollten Probe-Transaktion.
--
-- Damit 0155 wie ein ERSTER Lauf arbeitet (wie auf der echten Datenbank):
-- die Sicherung weg, 0155 legt sie neu an.
drop schema rechte_sicherung cascade;

-- Wer das Recht sonst nur ueber PUBLIC haette (Systemrollen), bekommt es fuer
-- die Probe ausdruecklich: So isoliert die Probe Schritt 3 fuer
-- authenticated. Ohne das braeche 5a ab, weil z. B. authenticator SELECT auf
-- teams verloere; Tabellenrechte ueber PUBLIC sind keine benannte Ausnahme
-- (nur EXECUTE ist es).
create sequence public.zz_f2_seq;
do $aufbau$
declare r record;
begin
  for r in select rolname from pg_roles
           where rolname not in ('anon', 'authenticated', 'postgres')
             and not has_table_privilege(oid, 'public.teams'::regclass, 'SELECT') loop
    execute format('grant select on public.teams to %I', r.rolname);
  end loop;
  for r in select rolname from pg_roles
           where rolname not in ('anon', 'authenticated', 'postgres')
             and not has_column_privilege(oid, 'public.profiles'::regclass, 'consent_accepted_at', 'UPDATE') loop
    execute format('grant update (consent_accepted_at) on public.profiles to %I', r.rolname);
  end loop;
  for r in select rolname from pg_roles
           where rolname not in ('anon', 'authenticated', 'postgres')
             and not has_sequence_privilege(oid, 'public.zz_f2_seq'::regclass, 'USAGE') loop
    execute format('grant usage on sequence public.zz_f2_seq to %I', r.rolname);
  end loop;
end
$aufbau$;

-- Funktion: are_friends hat vor 0155 schon PUBLIC=X; authenticated verliert
-- seinen eigenen Eintrag.
revoke execute on function public.are_friends(uuid, uuid) from authenticated;
-- Tabelle: teams SELECT nur ueber PUBLIC.
revoke select on public.teams from authenticated;
grant select on public.teams to public;
-- Spalte: profiles.consent_accepted_at UPDATE nur ueber PUBLIC (die Tabelle
-- selbst gibt authenticated kein UPDATE).
revoke update (consent_accepted_at) on public.profiles from authenticated;
grant update (consent_accepted_at) on public.profiles to public;
-- Sequenz: USAGE nur ueber PUBLIC.
revoke usage on sequence public.zz_f2_seq from authenticated;
grant usage on sequence public.zz_f2_seq to public;
-- Standardrecht: postgres gibt authenticated auf neue Funktionen in public
-- nichts mehr.
alter default privileges for role postgres in schema public revoke execute on functions from authenticated;

-- Kontrolle des Aufbaus: authenticated hat alle vier wirksam, steht aber in
-- keiner der vier Rechtelisten.
select 'AUFBAU wirksam: ' || has_function_privilege('authenticated', 'public.are_friends(uuid,uuid)', 'EXECUTE')
  || ' ' || has_table_privilege('authenticated', 'public.teams', 'SELECT')
  || ' ' || has_column_privilege('authenticated', 'public.profiles', 'consent_accepted_at', 'UPDATE')
  || ' ' || has_sequence_privilege('authenticated', 'public.zz_f2_seq', 'USAGE')
  || ' | genannt: '
  || (select count(*) from pg_proc p, aclexplode(p.proacl) a where p.oid = 'public.are_friends(uuid,uuid)'::regprocedure and a.grantee = 'authenticated'::regrole)
  + (select count(*) from pg_class c, aclexplode(c.relacl) a where c.oid = 'public.teams'::regclass and a.grantee = 'authenticated'::regrole and a.privilege_type = 'SELECT')
  + (select count(*) from pg_attribute t, aclexplode(t.attacl) a where t.attrelid = 'public.profiles'::regclass and t.attname = 'consent_accepted_at' and a.grantee = 'authenticated'::regrole)
  + (select count(*) from pg_class c, aclexplode(c.relacl) a where c.oid = 'public.zz_f2_seq'::regclass and a.grantee = 'authenticated'::regrole and a.privilege_type = 'USAGE');
