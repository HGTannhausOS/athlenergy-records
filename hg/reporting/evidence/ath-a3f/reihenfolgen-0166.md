Reihenfolgen nach 0166 (lokal geprobt, je in einer Transaktion zurückgerollt;
Katalog danach jeweils gleich dem Stand nach 0166):

- **Erneutes 0164** bricht nach 0166 ohne Änderung ab („0164 abgebrochen:
  Andere Regeln als die vierzehn erwarteten fragen can_treat_player …“). Nach
  einem **erneuten Teil von 0078** (die Funktion) brechen 0166 („hat nicht
  den Rumpf aus 0164“) und 0164 ab; Weg: **Rückweg 0166, 0164, 0166**.
  Ebenso nach **Rückweg 0164**: Er läuft nach 0166 durch (Schritt 1: 0164
  false, 0166 true), danach brechen 0164 und 0166 ab; Weg: Rückweg 0166,
  0164, 0166. Beide Rückwege zusammen: erst Rückweg 0166, dann Rückweg 0164.
- **Erneutes 0154** bricht nach 0166 ohne Änderung ab („Die Regeln entsprechen
  weder dem Stand vor noch dem nach 0154“: sie kennt `pain_reports_insert`
  und `_update` aus 0078). **Rückweg 0154** läuft nach 0166 durch (er fasst
  nur Leseregeln an); ein 0154 danach bricht ab. Weg: **Rückweg 0166, dann
  0154 (oder Rückweg 0154 und 0154), dann 0166**.
- **Erneuter Teil von 0078 oder 0080** (eine `…_write`-Regel `for all`):
  Schritt 1 zeigt Zeile 0166 false; der Rückweg 0166 bricht dann ab („weder
  dem Stand nach noch dem vor 0166“). **0166 noch einmal**: Sie meldet
  „entfernt die wieder angelegten for-all-Regeln auf: …“ und endet wie nach
  dem ersten Lauf.
- **0165** erneut und **Rückweg 0165** laufen nach 0166 durch, 0165 danach
  auch (sie vergleichen nur ihre eigenen Tabellen; `injury_notes_insert`
  bleibt).
- **Rückweg 0155** läuft nach 0166 durch; Schritt 1 zeigt 0155 false, 0166
  true (lokal hatte PUBLIC vor 0155 nichts auf den Tabellen, darum behielt
  `authenticated` seine Rechte). Danach bricht 0166 ab („anon oder PUBLIC hat
  Rechte … Erst 0155, dann 0166“); **0155 noch einmal** genügt lokal. Stand
  vor 0155 dort etwas bei PUBLIC, gibt 0155 `authenticated` ausdrücklich, was
  es nur über PUBLIC hatte, also auch DELETE: dann **0166 noch einmal**
  (gelesen, nicht gelaufen). Rückweg 0166 und Rückweg 0155 sind voneinander
  unabhängig (beide Reihenfolgen laufen durch).
- **Ein fremder `search_path` der Sitzung** stört nicht: 0166 und ihr Rückweg
  setzen ihn selbst (geprobt mit `pg_catalog, pg_temp` vor jeder Datei, wie
  ihn 0155 in derselben Transaktion hinterlässt; ohne diese Zeile brach 0166
  dort ab).
