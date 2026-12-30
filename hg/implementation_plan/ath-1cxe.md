# Implementation Plan — ath-1cxe

Stand: 31.12.2026, Rahmen nach Planprüfung critical 1. **Noch nicht baufertig und nicht zur Freigabe.** Wird am Ende von Sprint 4 fertig geplant, wenn ath-pz7.8, ath-pz7.9 und ath-pz7.10 ihre Seiten ersetzt haben.

## Task
Die übrigen stillen Lesefehler auf Live, Vergleich, Matchday, Conditioning und Monitoring-Übersicht beheben und mit einem Prüfwerkzeug verhindern, dass neue dazukommen.

## Was der Plan dann festlegen muss
- Die 17 Stellen mit Zeile am dann gültigen Stand, je mit Entscheidung: Lader mit Satz, Hinweis am Ort oder markierte Ausnahme.
- Prüfwerkzeug: den Erkenner aus `scripts/test-schreibpruefung.mjs` auf Lesungen erweitern, keinen zweiten bauen. Er folgt den Aufrufen in `lib/`, sonst verschwindet eine verschobene Abfrage aus der Zählung.
- Grenze je Seite, nicht als Summe, neben den Zahlen in `scripts/ladezeit/budget.json`.
- Conditioning: fehlende Spalte (0070) von echtem Fehler unterscheiden. Vorher Abfrage bei HG: `select count(*) from information_schema.columns where table_schema = 'public' and table_name = 'diagnostics' and column_name in ('mas','mss','max_acc','max_dec');` (erwartet 4).
- Verschobene Abfragen laufen über `selectIn`/`selectAll`; innere Runden der Lader im Bericht nennen, weil der Zähler sie nicht sieht.
