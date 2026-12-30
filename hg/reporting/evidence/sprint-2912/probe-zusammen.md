# Probe: sechs wartende Aufgaben zusammen (30.12.2026)

Basis `entwicklung` a49c9bb, dann in dieser Reihenfolge: ath-yrj f086a7a · ath-kks 26754e4 · ath-0qsa e02fba5 · ath-9i8e bd29f07 · ath-03c 1007061 · ath-hskc f996dbe.
Ergebnis: Branch `review/probe-zusammen` 8c3b084 (nur lokal), Baum `d5ab6f3318fa6ed37137fe610b579061938468b8`.

- Code: keine Konflikte. Doku-Tabellen: mit `dreiwege.py` gelöst; zwei Zeilen in ARCHITEKTUR.md hatten zwei Aufgaben geändert (`ampelzeile.py` bei 9i8e, `zeile3.py` bei 03c „Hat die Datenbank dieses Konto gesperrt“). Zeilensummen aller vier Dokumente gleich der Summe der Zweige.
- tsc und 160 von 160 Testskripten; `next build` exit 0.
- Nicht gelaufen: Browser über alle sechs zusammen; angriffe.mjs (einzige Migration 0172 an ath-yrj geprüft).

Beim echten Merge in derselben Reihenfolge muss derselbe Baum herauskommen; dann gilt dieser Lauf.

## Mit ath-2su (siebte Aufgabe)

Dazu ath-2su 32e719f → 8938b3d, Baum `5aea6c5dab89cd56a85378ccd957d4b09b54f10b`. Nur Doku-Konflikte. Ergebnis: GRUEN – tsc und 160 von 160 Testskripten (184.9 s, 3 nebeneinander); Build siehe bau-probe7.txt.
