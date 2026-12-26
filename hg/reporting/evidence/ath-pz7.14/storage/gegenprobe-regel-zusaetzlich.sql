-- Gegenprobe ath-pz7.14 Durchgang 2: eine ZUSAETZLICHE Regel auf einer der neun Tabellen.
-- Laeuft nur in derselben Transaktion wie die Migration (lauf.mjs vorab), rollback.
-- Erwartet: Der Regelvergleich von 0153 bricht ab und nennt hrv_probe_extra.
create policy hrv_probe_extra on public.hrv_entries for select using (true);
