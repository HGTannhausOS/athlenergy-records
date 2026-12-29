# Implementation Plan — ath-l31

## Task
Ein gesperrtes Konto (deaktiviert oder abgelaufen) kann Freundschaften nicht beenden, bestätigte Freunde lesen seine Kraft- und Testwerte weiter. Die Datenbank gibt Freunden künftig nichts heraus, solange eines der beiden Konten gesperrt ist.

## Context
- HG 29.12. (Dialog): „Datenbank sperrt (Recommended)“ statt Knöpfe auf „Kein Zugang“. Gilt damit auch für deaktivierte Konten ohne Sitzung und endet mit dem Entsperren. Muss vor dem großen Update erledigt sein.
- `are_friends` (letzte Fassung 0139): einzige Entscheidung, ob ein Freund liest. `diagnostics` (seit 0153) und `estimated_1rm` (0138) lesen über `lesbare_spieler_kraft`, das `are_friends` ruft. Fehlt 0153 noch auf der echten Datenbank (Vermutung), ruft `diagnostics_select` sie dort direkt; beides führt hierher. Sie fragt heute nur nach `accepted`.
- 0168/0169: `zugang_pruefen` sperrt das **eigene** gesperrte Konto. Die Regel ist `active = false` oder `zugang_abgelaufen(rolle, eigen, mannschaft, verein, now())`; `zugang_abgelaufen` darf nur der Eigentümer ausführen, `are_friends` läuft als `security definer`.
- Damit steht „ist dieses Konto gesperrt?“ in der Datenbank an zwei Stellen, wenn hier neu zusammengesetzt wird. Fehlerarchiv ath-wam: genau diese Frage war schon dreimal beantwortet. Entscheidung: `zugang_pruefen` bleibt trotzdem unberührt, weil es vor jeder Anfrage läuft und sein Rumpf in 0169 und im Fahrplan festgeschrieben ist. Dafür gibt es eine dauernde Wache (Storage).
- 0138 und 0153 vergleichen in ihrer Selbstprüfung `lesbare_spieler_kraft` mit `are_friends`; beide ändern sich gemeinsam.
- `src/app/training/freunde/[friendId]/page.tsx` entscheidet nach `friendships.status` und liest die Werte dann als Nutzer. Ohne Anpassung stünde dort nach der Sperre ein Vergleich ohne Werte des Freundes: Leerwert als Messwert.
- Gesendete Anfrage, nach der Sperre angenommen: `accepted`, aber gelesen wird erst nach dem Entsperren.
- ath-yrj behandelt nur Zyklus- und VBG-Freigaben; Freundschaften sind mit dieser Aufgabe erledigt.
- Skills `migration`, `datenschutz`. Nächste freie Nummer heute 0170; ath-kks plant ebenfalls eine Migration, die Nummer vergibt der Lead beim Bau.
- Ledger: N 103/60 · G 56/15. Ausnahme: Klasse a. Kein Hygiene-Eintrag nennt die Freunde-Seiten.
- **Hygiene in den Testdateien (h, alle S), nicht eingefaltet:** ath-ru7, ath-hl3, ath-0gi, ath-26e, ath-ly2 (`angriffe.mjs`), ath-uca, ath-r0s, ath-8ue (`test-migrations.mjs`). Grund: acht andere Kontrollen ohne Bezug zur Freundes-Sperre; fünf gehören zur Gruppe `rechte`, die ath-9b1 als Gruppen-Durchgang vorschlägt, zwei davon brauchten eine eigene Migration.
- **Weitere Leser von `are_friends`:** `angriffe.mjs` (Freundesfälle), `messwerte-rechte.mjs` (Rolle `freund_an`), Ausnahme-Begründung in `test-migrations.mjs`. Bleiben grün, weil die Demo-Freunde nicht gesperrt sind.
- **Was der Freund trotzdem schließen kann:** Bestätigte Freundschaft und „gerade kein Vergleich“ heißt, dass das Konto gesperrt ist. Kein Gesundheitswert, aber eine Auskunft; HG 29.12.: in Ordnung.
- Ersetzt den ersten Entwurf (Knöpfe), den critical 1 geprüft hat.
- **Planprüfung critical 2 (concerns, 10 Befunde, alle h):** eingearbeitet, unten „c2-n“. Kein anderer Leseweg eines Freundes gefunden.

## Overall goal
Solange ein Konto gesperrt ist, liest kein Freund seine Werte, weder in der App noch an ihr vorbei. Die Freundschaft selbst bleibt und wirkt nach dem Entsperren wieder.

## Agent tasks
### Frontend
- `freunde/[friendId]/page.tsx`: Ob verglichen werden darf, sagt `are_friends` (rpc, Nutzer-Client), in der Runde, in der heute die Freundschaft gelesen wird. Freundschaft bestätigt, Regel sagt nein: „Mit <Name> ist gerade kein Vergleich möglich.“ Den Grund nennt die Seite nicht, denn eine Sperre geht den Freund nichts an. Dieser Satz kommt nur, wenn alle drei Abfragen (Freundschaft, Profil, Regel) ohne Fehler sind.
- Ein Fehler in einer der drei führt auf die Fehlerseite (c2-7). Das ist neu: Heute wird er verschluckt, und dort steht „Vergleich nur mit bestätigten Freunden möglich.“
- Grenze: Greift die Sperre genau zwischen zwei Abfragen, steht einmal „Noch nichts gemeinsam“.
- Kein Wert des Freundes wird vor dieser Entscheidung gelesen. Die Liste der Freunde bleibt unverändert.
### Backend
not needed for this task
### Storage
- Migration `<nächste Nummer>_freunde_sehen_gesperrte_nicht.sql`:
  - eine Hilfsfunktion `konto_gesperrt(uuid)` (**ohne** `security definer`, c2-2: gerufen nur aus `are_friends`, das schon mit Eigentümerrechten läuft; `stable`, fester `search_path`, nie `null`, Ausführrecht nur für den Eigentümer), die Profil, Mannschaft und Verein genau wie `zugang_pruefen` liest und `zugang_abgelaufen` ruft. `zugang_pruefen` bleibt Zeichen für Zeichen unverändert, weil Fahrplan und 0169 seinen Rumpf prüfen.
  - `are_friends`: wie 0139, dazu keines der beiden Konten gesperrt. Merkmale bleiben. Danach ausdrücklich `revoke` von public und anon, `grant execute` an authenticated und service_role (c2-1), sonst wird `test-migrations.mjs` durch den Aufruf der Seite rot.
  - Bricht ohne Änderung ab, wenn 0169 fehlt oder der Rumpf von `are_friends` weder der aus 0139 noch der eigene ist (c2-3: ein zweiter Lauf muss durchgehen).
  - Selbstprüfung (c2-4), ohne bleibende Änderung an Daten:
    - feste Fälle in zurückgenommenen Unterblöcken wie in 0169, je `konto_gesperrt` gegen den Wurf von `zugang_pruefen`: deaktiviert (vorhandenes Konto, falls es eins gibt), eigenes Datum, Mannschaft und Verein gestern, ohne Mannschaft, nur `profiles.club_id` abgelaufen (frei), Betreuer in abgelaufener Mannschaft (frei), letzter gültiger Tag (frei), ohne Profil (frei);
    - dazu jedes vorhandene Konto und jede bestätigte Freundschaft: neue Antwort = alte Regel und keiner gesperrt.
    - Gegenprobe im Bericht mit drei falschen Fassungen: `join` statt `left join`, `profiles.club_id`, ohne `active`.
  - Zählabfrage ohne Platzhalter: wie viele bestätigte Freundschaften heute ein gesperrtes Konto betreffen, getrennt nach deaktiviert und abgelaufen.
  - Rückweg unter `supabase/rueckweg/`. Der Rückweg von 0169 bricht künftig ab, solange `konto_gesperrt` da ist (c2-6), sonst scheitert danach jedes Lesen über Freunde.
  - Die Zeile im Fahrplan entsteht zusammen mit der Migration, weil `test-migrations.mjs` sie sofort verlangt; der Lead beauftragt sie mit.
- **Dauernde Wache gegen zwei Antworten** (c2-5):
  - `angriffe.mjs`: je Sperrart ein Fall, Freund liest nichts, nach dem Entsperren wieder. Auch der Fall „der Lesende ist gesperrt“, den HTTP nicht zeigt (c2-8).
  - `test-migrations.mjs`: Eine spätere Migration, die `zugang_pruefen` oder `zugang_abgelaufen` ändert, ohne `konto_gesperrt` in derselben Datei zu ersetzen, ist rot, und umgekehrt. Selbsttest mit heiler und kaputter Fassung.
- Probe am lokalen Stack (eigener Abschnitt in `scripts/sicherheit/`), Konto A mit Freund F über HTTP:
  1. A aktiv: F liest `diagnostics` und `estimated_1rm` von A.
  2. A deaktiviert; A abgelaufen; Mannschaft abgelaufen; Verein abgelaufen: F liest jeweils 0 Zeilen.
  3. A entsperrt: F liest wieder.
  4. Betreuer von A lesen in jedem Fall wie vorher; Freundschaft B–F ist unberührt.
  5. Offene Anfrage von A nach der Sperre angenommen: 0 Zeilen.
  Eigene Wegwerf-Mannschaft und eigener Verein, sonst sperrt die Probe Demo-Spieler anderer Durchgänge (c2-8). Aufräumen auch bei Abbruch.
- Laufzeit der zwei Lesewege vorher und nachher, lokal.
### Critical
Review depth: deep — Leserecht auf Diagnostik, neue Funktion mit Eigentümerrechten.
Look at:
- `konto_gesperrt` — dieselbe Antwort wie `zugang_pruefen` für jede Kombination, auch ohne Mannschaft, ohne Profil und für Betreuer; niemand kann damit fremde Sperren erfragen.
- `are_friends` — keine Rolle liest mehr als vorher, Betreuer nicht weniger; nur Beteiligte bekommen eine Antwort.
- `lesbare_spieler_kraft` und alle übrigen Rufer von `are_friends` — nichts anderes ändert sich ungewollt.
- Vergleichsseite — nie ein Vergleich mit leeren Werten; der Satz nennt die Sperre nicht.
- Migration — Abbruch, Reihenfolge nach 0169, Rückweg, erneutes Ausführen.
- Probe — jede Prüfung kann rot werden.
### Device check
Lanes: web, Port 3114.
Start data: zwei befreundete Demo-Athleten A und F mit gemeinsamen Kraft- und Testwerten.
Steps (web, iPhone-Ansicht, als F):
  1. Vergleich mit A öffnen → Werte beider.
  2. Der Lead lässt A's Zugang ablaufen, F lädt neu → „Mit <Name> ist gerade kein Vergleich möglich.“, keine Zahl von A.
  3. Freunde-Liste → A steht noch da, „Entfernen“ geht.
  4. Der Lead entsperrt A, F öffnet den Vergleich → Werte wie in Schritt 1.
### Documentation
`ARCHITEKTUR.md` (Wann liest ein Freund Werte?), `docs/aenderungen.md`, `docs/datenschutz/gesundheitsdaten.md` (auch, was ein Freund aus dem Satz schließen kann), `ARCHITEKTUR.md` Zeile 25 (die Sperr-Regel steht in SQL zweimal, ihre Wache), `docs/fehlerarchiv.md`, `docs/grosses-update.md` (Reihenfolge nach 0169, Zählabfrage, Kontrolle nachher, Rückweg: erst dieser, dann 0169).

## Controls per layer
- **Datenbank:** Selbstprüfung fängt eine Abweichung zwischen beiden Sperr-Regeln auf jeder Datenbank; die Probe fängt weiter lesende Freunde und Betreuer, die etwas verlieren.
- **Seite:** device fängt einen leeren Vergleich. Einen Lesefehler sieht device nicht: critical liest ihn.
- **Später:** Die Wache in `test-migrations.mjs` läuft bei jedem `check.mjs`, die Fälle in `angriffe.mjs` in jedem CI-Lauf (derzeit gesperrt, also lokal).
- **Offen:** echte Datenbank, Safari am iPhone.

## Sequencing
storage → frontend → critical (Diff) → device → docs bei `/team:close-task`. Unabhängig von ath-jmw3; die lokale Datenbank ist mit anderen Durchgängen abzustimmen. Reihenfolge zum Code: Die Seite ruft `are_friends`, das es schon gibt; Code und Migration sind frei, die Migration nach 0169.

## Acceptance criteria
- [ ] Ist ein Konto deaktiviert oder abgelaufen (eigenes Datum, Mannschaft, Verein), liest kein Freund seine Kraft- und Testwerte (über HTTP gemessen).
- [ ] Nach dem Entsperren liest der Freund wieder, ohne neue Anfrage.
- [ ] Betreuer und andere Freundschaften lesen genau wie vorher.
- [ ] Die Vergleichsseite zeigt in dem Fall einen Satz statt leerer Werte und nennt die Sperre nicht.
- [ ] Migration bricht ohne 0169 ab, läuft zweimal, hat einen Rückweg; `check.mjs`, `next build`, `angriffe.mjs` grün.

## Gate A decisions
- HG 29.12.2026, Dialog: „Datenbank sperrt (Recommended)“ statt „Knöpfe auf ‚Kein Zugang‘“ oder „Beides“.
- HG 29.12.2026, Dialog Satz: „Ja, so lassen (Recommended)“ statt „Unauffälliger“; in den Datenschutz-Unterlagen festhalten.
- HG 29.12.2026, Dialog Beads: „Beides übernehmen (Recommended)“: Bead angepasst, Befund Kader-Platz zurückgestellt angelegt.
- HG 29.12.2026, Dialog „Gate A für ath-l31 freigeben, ohne die acht kleinen Mängel-Einträge?“: „Freigeben (Recommended)“.
- CI: GitHub-Läufe gesperrt (ath-ruq); stattdessen lokal `check.mjs`, `next build`, `angriffe.mjs` und die Probe.
