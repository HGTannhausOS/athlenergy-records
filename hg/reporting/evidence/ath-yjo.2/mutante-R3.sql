-- critical Runde 2, R3: keine Mutante der Funktion, sondern der Probe-Vorbedingung.
-- Jede neue Notiz traegt schon den Merkwert; aendereNotiz muss mit Exit 2 abbrechen
-- („hat den Merkwert schon – Probe waere wertlos“), statt 1 als „geschrieben“ zu lesen.
alter table public.injury_notes alter column read_at set default '2001-01-01 00:00:00+00';
