with z as (
  select v.*, v.id is null as leer, coalesce(v.token like 'revoked:%', false) as wz
  from (select * from public.vbg_consents union all select (null::public.vbg_consents).*) v
), b as (
  select z.leer, z.status, z.id, x.bedingung, x.gilt, x.verletzt
  from z cross join lateral (values
    ('E01 angelegt in der Zukunft', true,
       z.created_at > now() + interval '10 minutes'),
    ('E02 Link ohne Anforderer (created_by)', not z.wz,
       z.created_by is null),
    ('E03 Link ohne Widerrufslink in der Form der App', not z.wz,
       coalesce(z.revoke_token !~ '^[A-Za-z0-9_-]{43}$', true)),
    ('E04 Link mit anderen Zwecken als den vier der App', not z.wz,
       z.purposes is distinct from array['stammdaten', 'belastung', 'verletzungen', 'belastungssteuerung']::text[]),
    ('E05 Link nicht in der Form der App (43 Zeichen)', not z.wz,
       z.token !~ '^[A-Za-z0-9_-]{43}$'),
    ('E06 Link-Frist nicht 30 Tage ab Anlage', not z.wz,
       abs(extract(epoch from z.token_expires_at - z.created_at) - 2592000) > 600),
    ('E07 offen, aber Erteilt-Felder gesetzt', not z.wz and z.status = 'pending',
       z.granted_at is not null or z.text_id is not null),
    ('E08 offen oder erteilt, aber Widerrufsfelder gesetzt', not z.wz and z.status in ('pending', 'granted'),
       z.revoked_at is not null or z.revoked_by is not null or z.revoked_note is not null),
    ('E09 zweite Unterschrift unvollstaendig', not z.wz,
       (z.guardian2_name is null) <> (z.guardian2_at is null)
       or (z.guardian2_name is null) <> (coalesce(z.guardian2_relation, '') = '')
       or coalesce(char_length(btrim(z.guardian2_name)) < 3, false)),
    ('E10 Mitzeichnung unvollstaendig', not z.wz,
       (z.minor_cosign_name is null) <> (z.minor_cosign_at is null)
       or coalesce(char_length(btrim(z.minor_cosign_name)) < 3, false)),
    ('E11 erteilt ohne Zeitpunkt (granted_at)', not z.wz and z.status = 'granted',
       z.granted_at is null),
    ('E12 erteilt ohne Nachweis (IP und Browser leer)', not z.wz and z.status = 'granted',
       z.proof_ip is null and z.proof_user_agent is null),
    ('E13 erste Unterschrift fehlt oder kuerzer als 3 Zeichen', not z.wz and z.status = 'granted',
       z.signer_name is null or char_length(btrim(z.signer_name)) < 3),
    ('E14 Unterschrift ohne Verhaeltnis', not z.wz and (z.status = 'granted' or z.signer_name is not null),
       coalesce(z.signer_relation, '') = ''),
    ('E15 Eltern-Einwilligung mit Verhaeltnis selbst', not z.wz and z.scope = 'guardian',
       coalesce(z.signer_relation, '') = 'selbst' or coalesce(z.guardian2_relation, '') = 'selbst'),
    ('E16 erteilt ausserhalb der Frist oder vor der letzten Unterschrift', not z.wz and z.status = 'granted',
       coalesce(z.granted_at < z.created_at - interval '10 minutes'
             or z.granted_at > z.token_expires_at + interval '10 minutes'
             or z.granted_at > now() + interval '10 minutes'
             or z.granted_at < greatest(z.guardian2_at, z.minor_cosign_at) - interval '10 minutes', false)),
    ('E17 Unterschrift ausserhalb der Frist', not z.wz,
       coalesce(z.guardian2_at not between z.created_at - interval '10 minutes' and z.token_expires_at + interval '10 minutes', false)
       or coalesce(z.minor_cosign_at not between z.created_at - interval '10 minutes' and z.token_expires_at + interval '10 minutes', false)),
    ('E18 ueber den Link widerrufen, Felder nicht wie die App', not z.wz and z.status = 'revoked',
       z.revoked_at is null or z.revoked_by is distinct from z.scope or z.revoked_note is not null),
    ('E19 ueber den Link widerrufen, ohne Nachweiszeile', not z.wz and z.status = 'revoked',
       not exists (select 1 from public.vbg_consents w
                    where w.player_id = z.player_id and w.token like 'revoked:%' and w.created_by is null
                      and w.revoked_by = z.scope
                      and abs(extract(epoch from w.revoked_at - z.revoked_at)) <= 600)),
    ('E20 Widerrufszeile nicht widerrufen', z.wz,
       z.status <> 'revoked'),
    ('E21 Widerrufszeile: Zeitpunkte nicht wie die App', z.wz,
       z.revoked_at is null or z.revoked_at <> z.token_expires_at
       or abs(extract(epoch from z.created_at - z.revoked_at)) > 600),
    ('E22 Widerrufszeile: Urheber nicht wie die App', z.wz,
       case z.revoked_by
         when 'club' then z.created_by is null
         when 'self' then z.created_by is not null or z.scope <> 'self' or z.revoked_note is null
         when 'guardian' then z.created_by is not null or z.scope <> 'guardian' or z.revoked_note is null
         else true end),
    ('E23 Widerrufszeile mit Feldern eines Link-Vorgangs', z.wz,
       z.signer_name is not null or z.signer_relation is not null or z.guardian2_name is not null
       or z.guardian2_relation is not null or z.guardian2_at is not null or z.minor_cosign_name is not null
       or z.minor_cosign_at is not null or z.granted_at is not null or z.text_id is not null
       or z.revoke_token is not null or z.proof_ip is not null or z.proof_user_agent is not null
       or z.purposes is not null or z.sole_custody),
    ('E24 Widerrufszeile nicht in der Form der App', z.wz,
       z.token !~ '^revoked:[A-Za-z0-9_-]{43}$')
  ) x(bedingung, gilt, verletzt)
)
select bedingung,
       count(*) filter (where not leer and gilt) as geprueft,
       count(*) filter (where not leer and gilt and verletzt is not false and status = 'pending') as auffaellig_offen,
       count(*) filter (where not leer and gilt and verletzt is not false and status = 'granted') as auffaellig_erteilt,
       count(*) filter (where not leer and gilt and verletzt is not false and status = 'revoked') as auffaellig_widerrufen
from b group by bedingung
union all
select 'Zeilen mit mindestens einer Auffaelligkeit',
       (select count(*) from public.vbg_consents),
       count(distinct id) filter (where status = 'pending'),
       count(distinct id) filter (where status = 'granted'),
       count(distinct id) filter (where status = 'revoked')
from b where not leer and gilt and verletzt is not false
order by 1;
