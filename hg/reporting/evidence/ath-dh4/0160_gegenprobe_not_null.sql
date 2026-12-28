-- Gegenprobe ath-dh4 (nur im Scratch): nimmt token_expires_at das not null.
alter table public.vbg_consents
  alter column token_expires_at drop not null;
