-- ============================================================
-- 0159: IP-Adresse und Browserkennung der VBG-Einwilligungen werden nach der
--       Frist wirklich geloescht, taeglich von selbst (ath-dh4)
-- ============================================================
-- WAS FALSCH WAR. `vbg_purge_consent_proof()` (0093) leert IP-Adresse und
-- Browserkennung nach der Frist des Vereins, aber
--   1. nichts ruft sie auf: Die Frist stand im Text, gehalten wurde sie nie;
--   2. sie nimmt nur Zeilen mit `granted_at`. Die App schreibt IP und Kennung
--      aber bei JEDER Unterschrift, `granted_at` erst bei der letzten. Bleibt
--      eine Einwilligung unvollstaendig (die zweite Unterschrift fehlt, der
--      Link laeuft ab, oder sie wird vorher widerrufen), behielte sie IP und
--      Kennung fuer immer (Planpruefung ath-dh4 D1).
--
-- WAS 0159 LOESCHT: nur `proof_ip` und `proof_user_agent`, nur nach der Frist.
-- Die Einwilligung selbst (Status, Namen, Verhaeltnis, Zeitpunkte, Fassung,
-- Zwecke, Widerruf) bleibt Zeichen fuer Zeichen: Sie ist der Nachweis nach
-- Art. 7 Abs. 1. Das UPDATE setzt keine andere Spalte.
--
-- WANN DIE APP DIE SPALTEN SCHREIBT – woertlich aus
-- src/app/admin/progress/vbg/consent-actions.ts:
--
--   requestConsent, Zeile 129 und 135 (neuer Link):
--     const expires = new Date(Date.now() + TOKEN_DAYS * 86400000).toISOString();
--     token_expires_at: expires,
--   grantConsent, Zeile 320 (nach Ablauf keine Unterschrift mehr):
--     if (new Date(row.token_expires_at).getTime() < Date.now())
--       return { ok: false, message: "Dieser Link ist abgelaufen." };
--   grantConsent, Zeile 344-347 (JEDE Unterschrift):
--     const patch: Record<string, unknown> = {
--       proof_ip: ip,
--       proof_user_agent: ua ? ua.slice(0, 300) : null,
--     };
--   Zeile 352-358 (zweite Person, Minderjaehrige):
--     } else if (role === "guardian2") {
--       ...
--       patch.guardian2_at = nowIso;
--     } else {
--       ...
--       patch.minor_cosign_at = nowIso;
--   Zeile 393-394 (erst wenn alle Unterschriften da sind):
--     patch.status = "granted";
--     patch.granted_at = nowIso;
--   revokeByToken, Zeile 489 (Widerruf, auch einer unvollstaendigen):
--     .update({ status: "revoked", revoked_at: nowIso, revoked_by: row.scope })
--   revokeConsent (183-184) und der Nachweis in revokeByToken (508-509)
--   legen neue Zeilen OHNE IP und Kennung an; 0159 betrifft sie nicht.
--
-- Die erste Unterschrift (signer_name) hat KEINEN eigenen Zeitstempel. Sie
-- liegt aber immer vor `token_expires_at` (Zeile 320).
--
-- FRISTBEGINN (HG 27.12.2026, Gate A):
--   - vollstaendig erteilt (`granted_at` gesetzt): `granted_at`, wie bisher.
--     Auch nach einem spaeteren Widerruf; der Link ist dann zu (Zeile 318).
--   - nie vollstaendig erteilt („ab der letzten Aktivitaet“): der spaeteste
--     gespeicherte Zeitpunkt aus Unterschrift, Widerruf und Ablauf des Links:
--       greatest(guardian2_at, minor_cosign_at, revoked_at, token_expires_at)
--     (`greatest` uebergeht leere Werte). Weil `token_expires_at` darin
--     steht, verliert ein noch offener Link seinen Nachweis nie vor Ablauf
--     des Links plus Frist.
--   Danach dieselbe Frist: `proof_retention_days` des Vereins, sonst 365 Tage.
--
-- OHNE ZEITPUNKT: Den Fall gibt es nicht. `token_expires_at` ist `not null`
-- (0091:29), also hat jede unvollstaendige Zeile einen Fristbeginn. 0159
-- prueft die Spalte vorher und bricht sonst ohne Aenderung ab. Faellt die
-- Bedingung spaeter weg, bricht die Funktion selbst ab (eine Meldung im
-- Protokoll des Auftrags, nichts geleert), statt eine Zeile still zu
-- uebergehen oder still zu leeren.
--
-- GRENZE, BENANNT (Planpruefung D2, eigener Befund): Die Frist kommt vom
-- HEUTIGEN Verein des Athleten (profiles.team_id); ohne Mannschaft gelten 365
-- Tage. `vbg_consents` hat keine Vereinsspalte.
--
-- DER AUFTRAG (pg_cron): `vbg_nachweise_loeschen`, taeglich 03:17 in der
-- Zeitzone von pg_cron. Das ist die des Servers (cron.timezone; lokal GMT,
-- auf der echten Datenbank UTC angenommen, ungeprueft): 03:17 UTC = 04:17
-- Berliner Winterzeit (MEZ), 05:17 Sommerzeit (MESZ). Er laeuft als die Rolle,
-- die 0159 einspielt (postgres). Sein Befehl
--   select from generate_series(1, public.vbg_purge_consent_proof())
-- liefert so viele Zeilen, wie die Funktion geleert hat. pg_cron schreibt das
-- in cron.job_run_details.return_message als „SELECT <Zahl>“ (lokal belegt,
-- Bericht storage ath-dh4): So steht das Ergebnis jedes Laufs im Protokoll.
-- Ein erneutes 0159 entfernt zuerst jeden Auftrag dieses Namens und plant
-- dann einen: genau einer, auch wenn pg_cron gleichnamige nicht ersetzt
-- (Planpruefung D6).
--
-- RECHTE:
--   - vbg_purge_consent_proof: EXECUTE nur fuer postgres (fuehrt den Auftrag
--     aus). PUBLIC, anon, authenticated und, neu, service_role verlieren es:
--     Kein Weg der App ruft die Funktion (0139 gab es service_role).
--   - Schema cron: anon, authenticated, service_role bekommen nichts, und
--     0159 entzieht ihnen ausdruecklich alles auf Schema, Funktionen und
--     Tabellen. Ohne USAGE auf `cron` erreicht keine dieser Rollen eine
--     Funktion oder Tabelle darin; PostgREST stellt `cron` nicht bereit.
--   - GRENZE: Auf Supabase legt `supabase_admin` die Erweiterung an und gibt
--     PUBLIC EXECUTE auf cron.schedule, cron.unschedule und
--     cron.job_cache_invalidate sowie SELECT auf cron.job und
--     cron.job_run_details. postgres kann das nicht entziehen (es ist nicht
--     sein Recht; lokal belegt, Postgres meldet nicht einmal eine Warnung).
--     Wirksam sperrt die fehlende USAGE auf `cron`; das prueft die
--     Selbstpruefung unten und scripts/sicherheit/angriffe.mjs, Abschnitt
--     „Nachweis-Loeschung“, als anon, Spieler, Athletiktrainer und
--     service_role.
--
-- ALLES ODER NICHTS: eine Transaktion. Laesst das Projekt pg_cron nicht zu,
-- scheitert `create extension`, und nichts bleibt zurueck (lokal belegt mit
-- einem unbekannten Erweiterungsnamen, mit und ohne Abbruch beim ersten
-- Fehler). Dann wird nichts geplant, die Funktion bleibt wie in 0093, und
-- der Bead bleibt offen (Plan ath-dh4: neue Aufgabe mit anderem Weg).
--
-- ============================================================
-- REIHENFOLGE: frei, zum Code beliebig (die App ruft die Funktion nicht).
-- Im Fahrplan in Schritt 4 nach 0158. Setzt nichts aus den 19 davor voraus.
-- Rueckweg: supabase/rueckweg/0159_rueckweg.sql (entfernt den Auftrag, stellt
-- die Funktion aus 0093 woertlich und ihre Rechte aus 0139 wieder her; die
-- Erweiterung pg_cron bleibt).
--
-- ============================================================
-- ABFRAGEN VOR DEM EINSPIELEN (aendern nichts, ohne Platzhalter):
--
-- 1) Gibt es pg_cron, und ist es schon da?
--
--   select name, default_version, installed_version
--   from pg_available_extensions where name = 'pg_cron';
--
--    Keine Zeile: das Projekt bietet pg_cron nicht an, 0159 scheitert.
--
-- 2) Was der erste Lauf leert, je Status, erteilt oder nicht. Dieselbe
--    Bedingung wie die Funktion unten, als reine Abfrage (der SQL-Editor
--    wird nicht mit `begin … rollback` um die Funktion herum gefragt: ob er
--    das zuruecknimmt, ist ungeprueft). Lokal belegt: dieselbe Zahl wie die
--    Funktion, an 13 Probezeilen aller Faelle (Bericht storage ath-dh4).
--
--   select c.status,
--          c.granted_at is not null as erteilt,
--          count(*) as mit_nachweis,
--          count(*) filter (where coalesce(c.granted_at,
--                   greatest(c.guardian2_at, c.minor_cosign_at, c.revoked_at, c.token_expires_at))
--                 < now() - make_interval(days => coalesce((
--                     select s.proof_retention_days
--                       from public.vbg_controller_settings s
--                       join public.profiles p on p.id = c.player_id
--                       join public.teams t on t.id = p.team_id
--                      where s.club_id = t.club_id), 365))) as erster_lauf_leert,
--          count(*) filter (where coalesce(c.granted_at,
--                   greatest(c.guardian2_at, c.minor_cosign_at, c.revoked_at, c.token_expires_at)) is null) as ohne_fristbeginn
--   from public.vbg_consents c
--   where c.proof_ip is not null or c.proof_user_agent is not null
--   group by 1, 2
--   order by 1, 2;
--
--    `erteilt` false sind die Zeilen, die 0093 nie erreicht hat (D1).
--    `ohne_fristbeginn` muss 0 sein.
-- ============================================================

begin;

do $pruef$
declare
  rumpf text;
begin
  if not exists (select 1 from pg_attribute
                  where attrelid = 'public.vbg_consents'::regclass
                    and attname = 'token_expires_at' and attnotnull and not attisdropped) then
    raise exception '0159 abgebrochen: vbg_consents.token_expires_at darf leer sein, dann haette eine unvollstaendige Einwilligung keinen Fristbeginn. Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  if to_regprocedure('public.vbg_purge_consent_proof()') is null then
    raise exception '0159 abgebrochen: public.vbg_purge_consent_proof() fehlt (0093). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into rumpf from pg_proc
   where oid = to_regprocedure('public.vbg_purge_consent_proof()');
  raise notice '0159: vbg_purge_consent_proof vorher %',
    case rumpf when '5f5ab016c3b581393b53821ca713530f' then 'wie 0093'
               when '0c6343321b7c0365032245ecbef883fd' then 'schon wie 0159'
               else 'mit unbekanntem Rumpf (md5 ' || rumpf || '), wird ersetzt' end;
end
$pruef$;

-- ---------- 1. Die Funktion: auch unvollstaendige Einwilligungen ----------
create or replace function public.vbg_purge_consent_proof()
returns integer language plpgsql security definer set search_path = public as $$
declare
  affected integer := 0;
begin
  -- Fristbeginn: erteilt -> granted_at; sonst die letzte Aktivitaet
  -- (HG 27.12.2026). Ohne Fristbeginn laut abbrechen statt still uebergehen.
  if exists (select 1 from public.vbg_consents c
              where (c.proof_ip is not null or c.proof_user_agent is not null)
                and coalesce(c.granted_at,
                      greatest(c.guardian2_at, c.minor_cosign_at, c.revoked_at, c.token_expires_at)) is null) then
    raise exception 'vbg_purge_consent_proof: Einwilligung mit Nachweis, aber ohne Fristbeginn. Nichts geleert.';
  end if;

  with defaults as (select 365 as days)
  update public.vbg_consents c
     set proof_ip = null, proof_user_agent = null
   where (c.proof_ip is not null or c.proof_user_agent is not null)
     and coalesce(c.granted_at,
           greatest(c.guardian2_at, c.minor_cosign_at, c.revoked_at, c.token_expires_at))
         < now() - make_interval(days => coalesce((
           select s.proof_retention_days
             from public.vbg_controller_settings s
             join public.profiles p on p.id = c.player_id
             join public.teams t on t.id = p.team_id
            where s.club_id = t.club_id
         ), (select days from defaults)));
  get diagnostics affected = row_count;
  return affected;
end;
$$;

comment on function public.vbg_purge_consent_proof() is
  'Loescht IP und Browserkennung von VBG-Einwilligungen nach Ablauf der je Verein eingestellten Frist (sonst 365 Tage), ab granted_at oder, nie erteilt, ab der letzten Aktivitaet (Unterschrift, Widerruf, Ablauf des Links). Laeuft taeglich als pg_cron-Auftrag vbg_nachweise_loeschen (0159).';

revoke all on function public.vbg_purge_consent_proof() from public, anon, authenticated, service_role;
grant execute on function public.vbg_purge_consent_proof() to postgres;

-- ---------- 2. pg_cron ----------
-- Ohne Schemaangabe: Die Erweiterung legt sich selbst fest (lokal pg_catalog,
-- Schema `cron` fuer ihre Objekte). Planpruefung D5: Die Quellen widersprechen
-- sich bei `with schema`; ohne Angabe gibt es nichts zu widersprechen.
create extension if not exists pg_cron_gibt_es_nicht;

revoke all on schema cron from public, anon, authenticated, service_role;
revoke all on all functions in schema cron from public, anon, authenticated, service_role;
revoke all on all tables in schema cron from public, anon, authenticated, service_role;

-- ---------- 3. Der Auftrag: erst jeden gleichnamigen entfernen, dann einen ----------
select cron.unschedule(jobid) from cron.job where jobname = 'vbg_nachweise_loeschen';
select cron.schedule('vbg_nachweise_loeschen', '17 3 * * *',
  'select from generate_series(1, public.vbg_purge_consent_proof())');

-- ---------- 4. Selbstpruefung ----------
do $pruef$
declare
  n integer;
  r text;
  rumpf text;
begin
  select count(*) into n from cron.job where jobname = 'vbg_nachweise_loeschen';
  if n <> 1 then
    raise exception '0159 abgebrochen: % Auftraege vbg_nachweise_loeschen statt 1. Nichts wurde geaendert, Ausgabe an Claude.', n;
  end if;
  select count(*) into n from cron.job
   where jobname = 'vbg_nachweise_loeschen' and schedule = '17 3 * * *' and active
     and command = 'select from generate_series(1, public.vbg_purge_consent_proof())'
     and username = current_user;
  if n <> 1 then
    raise exception '0159 abgebrochen: Auftrag vbg_nachweise_loeschen nicht wie geplant (Zeit, Befehl, Rolle oder aktiv). Nichts wurde geaendert, Ausgabe an Claude.';
  end if;
  foreach r in array array['anon', 'authenticated', 'service_role'] loop
    if has_schema_privilege(r, 'cron', 'usage') then
      raise exception '0159 abgebrochen: % darf das Schema cron benutzen. Nichts wurde geaendert, Ausgabe an Claude.', r;
    end if;
    if has_function_privilege(r, 'public.vbg_purge_consent_proof()', 'execute') then
      raise exception '0159 abgebrochen: % darf vbg_purge_consent_proof ausfuehren. Nichts wurde geaendert, Ausgabe an Claude.', r;
    end if;
    if has_function_privilege(r, 'cron.alter_job(bigint, text, text, text, text, boolean)', 'execute') then
      raise exception '0159 abgebrochen: % darf cron.alter_job ausfuehren. Nichts wurde geaendert, Ausgabe an Claude.', r;
    end if;
  end loop;
  if not has_function_privilege(current_user, 'public.vbg_purge_consent_proof()', 'execute') then
    raise exception '0159 abgebrochen: % (fuehrt den Auftrag aus) darf vbg_purge_consent_proof nicht ausfuehren. Nichts wurde geaendert, Ausgabe an Claude.', current_user;
  end if;
  select md5(regexp_replace(btrim(prosrc), '\s+', ' ', 'g')) into rumpf from pg_proc
   where oid = to_regprocedure('public.vbg_purge_consent_proof()');
  if rumpf <> '0c6343321b7c0365032245ecbef883fd' then
    raise exception '0159 abgebrochen: Rumpf von vbg_purge_consent_proof nach dem Ersetzen unerwartet (md5 %). Nichts wurde geaendert, Ausgabe an Claude.', rumpf;
  end if;
  raise notice '0159: Auftrag vbg_nachweise_loeschen einmal geplant (taeglich 03:17 Serverzeit); vbg_purge_consent_proof nimmt auch unvollstaendige Einwilligungen; anon, authenticated, service_role ohne Zugang zu cron und zur Funktion. Selbstpruefung ohne Abweichung.';
end
$pruef$;

commit;
