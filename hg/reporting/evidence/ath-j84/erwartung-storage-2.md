# Vorhersage storage Durchgang 2 (ath-j84), vor jedem Lauf geschrieben

Drei Mutanten, je als erfundene Migration `0168_mutante.sql` (statischer Test, an einer Kopie
unter `kopie/`) und als `--mutante14 <datei>` (Katalog in angriffe.mjs, zurueckgerollt):

- MA1 neue Tabelle, Spalte `references auth.users (id) on delete cascade`
  (`create table public.zz_m1 (id uuid primary key, wer uuid references auth.users (id) on delete cascade);`)
- MA2 dasselbe ueber `add column`
  (`alter table public.templates add column zz_m2 uuid references auth.users (id) on delete cascade;`)
- MA3 Tabelle in anderem Schema, Spalte cascade auf profiles
  (`create schema if not exists zz_s; create table zz_s.befund (id uuid primary key, wer uuid references public.profiles (id) on delete cascade);`)

## Vorher (Stand nach Durchgang 1, Dateien unveraendert)

Statischer Test (Kopie, `node kopie/scripts/test-migrations.mjs`): Abschnitt 8 meldet bei
MA1, MA2, MA3 nichts (blind). Rot werden nur die Fahrplan-Pruefungen, weil 0168 im Fahrplan
fehlt (nicht Abschnitt 8). Die Zeile „Loeschregeln: …“ bleibt in allen drei gruen.

Katalog (angriffe.mjs Abschnitt 14A): MA1 und MA2 gruen (blind, die Abfrage filtert auf
profiles und die Vorlagen). MA3 rot: Katalog-Zeile mit „zz_s.befund.wer: cascade auf profiles,
nicht in der Liste“; dazu die Selbsttests mit erwarteter Meldung null („heiler Stand“,
„neue Spalte ohne Loeschregel ist erlaubt“), weil die Mutante vor jedem Selbsttest laeuft.
Die Abschnitte B und C bleiben gruen (die neue Tabelle ist leer).

## Nachher (Durchgang 2)

Statischer Test: Zeile „Loeschregeln: …“ rot mit
- MA1: „zz_m1.wer: cascade auf auth.users“
- MA2: „templates.zz_m2: cascade auf auth.users“
- MA3: „zz_s.befund.wer: cascade auf profiles, nicht in der Liste“
Die Selbsttests von Abschnitt 8 bleiben gruen (sie laufen auf eigenen Dateien, nicht auf 0168).

Katalog: Katalog-Zeile rot mit denselben Texten (MA1 „zz_m1.wer: cascade auf auth.users“,
MA2 „templates.zz_m2: cascade auf auth.users“, MA3 wie vorher), dazu bei allen dreien die
Selbsttests mit erwarteter Meldung null (heiler Stand, die beiden „… ohne Loeschregel ist
erlaubt“). Die Selbsttests mit erwarteter Meldung bleiben gruen (ihre Meldung kommt zusaetzlich).
B und C gruen.

Heil (ohne Mutante): beide gruen, Katalog zaehlt 80 Schluessel auf profiles und 1 auf auth.users.

## FALSCH VORHERGESAGT (nachgetragen nach dem ersten Lauf nachher)

Der erste heile Lauf von angriffe.mjs nach der Aenderung war ROT (4 von 1081): Der Katalog
sieht 9 Schluessel auf auth.users, nicht 1. Die 8 weiteren sind Tabellen des Anmeldedienstes
selbst (auth.identities, auth.sessions, auth.mfa_factors, auth.one_time_tokens,
auth.oauth_consents, auth.oauth_authorizations, auth.webauthn_credentials,
auth.webauthn_challenges, alle cascade). Die Vorhersage „1 auf auth.users“ war falsch.
Nachbesserung: beide Pruefungen nehmen Tabellen im Schema auth aus (Selbsttestzeile dafuer im
statischen Test). Neue Vorhersage fuer den zweiten Lauf: heil gruen, Katalogzeile „80 Schluessel
auf profiles, 1 auf auth.users ausserhalb des Schemas auth“; die Mutanten wie oben beschrieben.
Statischer Test zusaetzlich SC (Ausnahme fuer Schema auth entfernt): genau 1 FAIL,
„Selbsttest Loeschregeln: Tabelle des Anmeldedienstes (Schema auth) …“.

## Zaehne der neuen Selbsttestzeilen (Mutation an der Pruefung selbst, Kopie), vor dem Lauf

- SA statischer Test, auth.users-Schleife liest ein Ziel, das es nicht gibt: genau 1 FAIL,
  „Selbsttest Loeschregeln: neue Spalte mit cascade auf auth.users“.
- SB statischer Test, `create table` wieder nur ohne Schema: genau 1 FAIL,
  „Selbsttest Loeschregeln: Tabelle in anderem Schema, cascade auf profiles“. Die Zeile ohne
  Loeschregel bleibt gruen, der echte Lauf auch (rechte_sicherung hat keine Fremdschluessel).
- Katalog (angriffe.mjs): keine Mutation an der Pruefung selbst. Eine Kopie der Datei truege
  die Demo-Anmeldedaten vom Kopf in den Scratch. Stattdessen dient der Lauf MA1 mit der ALTEN
  Datei (vorher) als Gegenprobe: dieselbe SQL wie die neue Selbsttestzeile „neue Spalte mit
  cascade auf auth.users“ (nur anderer Tabellenname), mit der alten Pruefung gruen = blind.
