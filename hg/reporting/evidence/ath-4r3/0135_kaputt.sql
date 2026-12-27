-- ============================================================
-- 0135_athleten_start
--
-- Die neue Startseite des Athleten (HG 25.11.2026, Varianten-Runde „A+++“):
-- Kalenderstreifen mit Trainings- und Spieltagen, Countdown zum naechsten
-- Spiel, die Termine des Tages mit Uhrzeit und eine Absage.
--
-- 1. training_days.start_time – Uhrzeit des Athletiktrainings. Bisher
--    kannte ein Trainingstag nur Woche und Wochentag; die Startseite zeigt
--    „17:30 Athletiktraining“ neben „19:00 Mannschaftstraining“ (die Zeit des
--    Mannschaftstrainings steht in training_groups). Null heisst „keine
--    Uhrzeit hinterlegt“ – dann steht dort nur „Athletiktraining“, keine
--    erfundene Zeit (CLAUDE.md Satz 2).
--
-- 2. match_days lesen auch die Athleten der eigenen Mannschaft. Bisher nur
--    Staff und Trainer (0103). Spieltage sind Termine der Mannschaft, keine
--    Gesundheitsdaten; Schreiben bleibt beim Athletiktrainer.
--
-- 3. training_absences – „Heute nicht dabei“. Standard ist Zusage: Es gibt
--    nur eine Zeile, wenn der Athlet absagt. Eine Absage gilt fuer den
--    ganzen Tag (Athletik- und Mannschaftstraining). BEWUSST OHNE
--    BEGRUENDUNG: Ein Freitext wie „krank“ waere eine Gesundheitsangabe
--    (Art. 9 DSGVO, Skill datenschutz) – die Absage sagt nur, DASS jemand
--    fehlt. Sehen duerfen sie der Athlet selbst, sein Athletiktrainer
--    (coaches_team) und der Trainer seiner Mannschaft – dieselbe Gruppe wie
--    bei den Spieltagen.
--
-- Aendert keine Daten (neue Spalte null, neue Tabelle leer, eine Policy neu
-- gefasst). Zaehlabfrage zur Kontrolle danach, ohne Platzhalter:
--   select (select count(*) from public.training_days where start_time is not null) as tage_mit_uhrzeit,
--          (select count(*) from public.training_absences) as absagen,
--          (select count(*) from pg_policies where tablename = 'match_days') as policies_spieltage;
--   -- erwartet direkt nach dem Einspielen: 0 | 0 | 2
--
-- Reihenfolge: ERST diese Migration, DANN der Code (Skill release,
-- Abschnitt 5) – die Startseite liest start_time und training_absences.
-- ============================================================

-- 1. Uhrzeit des Athletiktrainings -------------------------------------
alter table public.training_days
  add column if not exists start_time time;

comment on column public.training_days.start_time is
  'Uhrzeit des Athletiktrainings an diesem Tag (Startseite des Athleten). null = keine Uhrzeit hinterlegt.';

-- 2. Spieltage fuer die Athleten der eigenen Mannschaft ---------------
drop policy if exists match_days_select on public.match_days;
create policy match_days_select on public.match_days
  for select using (
    public.coaches_team(team_id)
    or exists ( select 1 from public.profiles me
                where me.id = auth.uid()
                  and me.role::text in ('trainer', 'player')
                  and me.team_id = match_days.team_id )
  );

-- 3. Absagen -----------------------------------------------------------
create tabel if not exists public.training_absences (
  id            uuid primary key default gen_random_uuid(),
  player_id     uuid not null references public.profiles (id) on delete cascade,
  absence_date  date not null,
  created_at    timestamptz not null default now(),
  unique (player_id, absence_date)
);

alter table public.training_absences enable row level security;

create index if not exists idx_training_absences_date
  on public.training_absences (absence_date);

-- Lesen: der Athlet selbst, sein Athletiktrainer, der Trainer seiner
-- Mannschaft. Die Mannschaft kommt aus dem Profil des Athleten (wie
-- can_view_player), nicht aus einer Kopie in der Zeile – sonst saehe nach
-- einem Wechsel der alte Trainer weiter mit.
drop policy if exists training_absences_select on public.training_absences;
create policy training_absences_select on public.training_absences
  for select using (
    player_id = auth.uid()
    or exists ( select 1 from public.profiles pl
                where pl.id = training_absences.player_id
                  and ( public.coaches_team(pl.team_id)
                        or exists ( select 1 from public.profiles me
                                    where me.id = auth.uid()
                                      and me.role::text = 'trainer'
                                      and me.team_id = pl.team_id ) ) )
  );

-- Schreiben: nur der Athlet fuer sich selbst.
drop policy if exists training_absences_insert on public.training_absences;
create policy training_absences_insert on public.training_absences
  for insert with check ( player_id = auth.uid() );

drop policy if exists training_absences_delete on public.training_absences;
create policy training_absences_delete on public.training_absences
  for delete using ( player_id = auth.uid() );

-- Rechte ausdruecklich (Supabase gibt neue Tabellen nicht mehr automatisch
-- frei, Skill migration Abschnitt 3). anon bekommt nichts.
grant select, insert, delete on public.training_absences to authenticated;
grant all on public.training_absences to service_role;
