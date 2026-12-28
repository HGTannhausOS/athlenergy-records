# Durchgang 2 (ath-a3f, storage) – Vorhersagen, VOR jeder Messung geschrieben

Stand am Anfang (gemessen, d2-stand.sql / d2-katalog-anfang.txt): 164 Migrationen,
hoechste 0166 (Fassung 22efd93), Katalog Byte fuer Byte gleich katalog-nach-0166.txt
aus Durchgang 1. pain_reports 150, rehab_plan_checks 0, 86 Profile (82 player,
je 1 admin, athletic_trainer, physio, trainer).

## 1. angriffe.mjs mit den neuen Proben, auf 0166 aus 22efd93 (Stand jetzt)

Neue Proben in Abschnitt 11: 60
- 16: Trainer, Athletiktrainer, Physio, Admin je
  „Schmerzbericht fuer sich an der Verletzung von pA anlegen“,
  „Reha-Haken fuer sich an der Verletzung von pA anlegen“,
  „eigene Zeile in pain_reports aendern“, „eigene Zeile in rehab_plan_checks aendern“
- 2: „Athlet ohne Zuordnung: eigene Zeile in pain_reports / rehab_plan_checks pB zuschreiben“
- 42: Loesch-Angriffe auf den sieben Tabellen ohne Loeschweg, je der sechs
  Schreiber, „nur die Regel (DELETE-Recht in der Probe zurueckgegeben)“

Vorhersage: genau die 16 Proben der ersten Gruppe rot („!!! OFFEN“), sonst alles
gruen: „16 von 924 Proben schlagen fehl“, Exit 1.
Grund: die alten vier Regeln fragen nur player_id = selbst; die zwei
Zuschreibe-Angriffe haelt WITH CHECK player_id = selbst; Loeschregeln gibt es auf
den sieben keine.

## 2. Nach der neuen 0166

„OK – 924 Proben“, Exit 0.

## 3. Mutanten auf der neuen 0166 (je ein Lauf, rote Proben Name fuer Name)

- C1 (critical, pain_reports_update using player_id = selbst, with check true): 5 rot
  - Athlet ohne Zuordnung: eigene Zeile in pain_reports pB zuschreiben
  - Trainer/Athletiktrainer/Physio/Admin: eigene Zeile in pain_reports aendern (4)
- C3 (critical, Loeschregel using (true) auf den sieben): 42 rot, genau die
  „nur die Regel“-Proben (6 Schreiber x 7 Tabellen)
- N1 (pain_reports_insert in der Form aus 22efd93, ohne Rolle): 4 rot,
  „<Konto>: Schmerzbericht fuer sich … anlegen“
- N2 (rehab_plan_checks_update in der Form aus 22efd93, ohne Rolle): 4 rot,
  „<Konto>: eigene Zeile in rehab_plan_checks aendern“
- M9 (Durchgang 1: pain_reports_insert player_id = selbst or can_treat_player): 7 rot
  - Physio/Athletiktrainer/Admin: Akte pain_reports anlegen (3, wie Durchgang 1)
  - Trainer/Athletiktrainer/Physio/Admin: Schmerzbericht fuer sich … anlegen (4, neu)
- M12 (Durchgang 1: rehab_plan_checks_insert with check (true)): 9 rot
  - die 5 aus Durchgang 1
  - Trainer/Athletiktrainer/Physio/Admin: Reha-Haken fuer sich … anlegen (4, neu)

## 4. Katalog

- Rueckweg 0166 (Fassung 22efd93) auf dem Stand jetzt, zurueckgerollt: Katalog
  gleich katalog-vor-0166.txt (Durchgang 1).
- Nach Rueckweg (22efd93) + neuer 0166: gegen d2-katalog-anfang.txt genau 8
  Zeilen anders auf jeder Seite: 4 REGEL (pain_reports_insert, _update,
  rehab_plan_checks_insert, _update) und 4 KOMM (deren Kommentare).
- Ketten K1-K7 mit den neuen Dateien: gleiche Abbrueche und Schritt-1-Werte wie
  in Durchgang 1; jeder Katalog eines Standes mit 0166 unterscheidet sich vom
  Katalog desselben Namens aus Durchgang 1 genau in diesen 8 Zeilen, jeder Stand
  ohne 0166 gar nicht.

## 5. Statische Pruefung (test-akte-schreibwege.mjs)

- Echter Lauf ueber src: gruen, wieder 33 Schreibaufrufe mit Nutzerzugang
  (insert 14, update 9, delete 8, upsert 2), 0 mit Dienstzugang.
- Kopie mit den Faellen von critical (F1-F7): mit dem alten Skript nur F4
  gemeldet (wie critical); mit dem neuen F1, F2, F3, F4, F5, F6 gemeldet, F7 nicht
  (steht in WAS ER NICHT SIEHT).
- Selbsttest: alle neuen Faelle gruen mit dem neuen Skript.

## 6. Laufzeit der Rollenfrage

Die Unterabfrage auf profiles nimmt keinen Bezug auf die Zeile: Postgres plant
sie als InitPlan, einmal je Abfrage (loops=1), nicht je Zeile. Zeitunterschied
alt/neu beim Aendern und Anlegen von 5 000 Zeilen: im Rauschen (geschaetzt,
ungeprueft bis zur Messung).

## 7. Kette d2-k0 (zurueckgerollt), vor dem Lauf

- S1-A: Zeile 0166 false (neue Schritt-1-Zeile verlangt die Rolle), die 31 anderen true.
- neue 0166 auf A: bricht ab (pain_reports und rehab_plan_checks weder vor noch nach).
- Rueckweg 22efd93 -> R: R gleich katalog-vor-0166.txt (Durchgang 1); S1-R 0166 false.
- neue 0166 -> N: Meldung "vorher 15"; S1-N 32 von 32 true. Zweiter Lauf N2 = N ("nachher 15").
- neuer Rueckweg zweimal: R2 = R3 = R; S1-R2 0166 false. 0166 erneut: N3 = N, S1-N3 32 true.
- Rueckweg 22efd93 auf N3: bricht ab.
- A gegen N: je 8 Zeilen anders (4 REGEL, 4 KOMM).
- 0166-nicht-athleten auf N3: pain_reports 150|150|0|-|0|0, rehab_plan_checks 0|0|0|-|0|0.
