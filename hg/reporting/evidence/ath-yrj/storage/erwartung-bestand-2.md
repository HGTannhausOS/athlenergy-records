# Erwartung vor der Messung – Bestandsprobe 0172, Durchgang 2 (probe-bestand2.mjs)

Geschrieben vor dem ersten Lauf. Alles in einer zurückgerollten Transaktion.

Aufbau (eigene Probekonten): Athletinnen P, Q, R; Athletiktrainer S, Physio S2.
Freigaben: P→S detail, P→S2 detail, Q→S detail, Q→S contraceptive, Q→S2 detail, R→S2 detail.
VBG: P, Q, R true. Dann ohne Auslöser (session_replication_role = replica) P und S deaktiviert.

Zählabfrage gegenüber dem Stand vor dem Aufbau (Basis):
- zyklus_freigaben: werden_beendet Basis+4, bleiben Basis+2
- davon_athletin_deaktiviert +2 (P→S, P→S2) · davon_athletin_aktiv_betreuer_deaktiviert +2 (Q→S zweimal)
- aktive_athletinnen_die_freigaben_verlieren +1 (Q) · deaktivierte_betreuer_mit_freigaben +1 (S)
- deaktivierte_athletinnen_mit_freigabe +1 (P) · vbg_freigaben +1 / +2 · protokoll Basis

Nach dem Rumpf von 0172 (ohne begin/commit): werden_beendet und alle davon-/Konten-Zeilen 0
(Basis vorher 0), bleiben unverändert, protokoll Basis+4; Protokoll der Probekonten genau die vier
Zeilen, jede einmal (P→S wird von beiden Seiten getroffen, einmal); VBG P false und Zeitpunkt leer,
Q und R true. Zweiter Lauf: nichts ändert sich.

Gegenproben (Rumpf verändert):
- E1 einmaliger Teil nur Athletin-Seite (wie Durchgang 1): Selbstprüfung bricht ab
  („2 Zyklus-Freigaben an deaktivierte Betreuerkonten stehen noch“).
- E1b dasselbe, Selbstprüfung ausgeschaltet: Probe rot bei werden_beendet (2 statt 0),
  davon_athletin_aktiv_betreuer_deaktiviert, Protokoll (2 statt 4).
- E3 protokolliert je Seite getrennt aus einem select (union all), dann löschen: Selbstprüfung grün,
  Probe rot: Protokoll 5 statt 4, P→S doppelt.
- E2 (Messung, keine Mutante): delete … using profiles (Join statt exists). Erwartung offen;
  ich weiß nicht, ob RETURNING eine Zeile mit zwei passenden Join-Zeilen einmal oder zweimal liefert.
