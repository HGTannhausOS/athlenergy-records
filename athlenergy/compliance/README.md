# athlenergy — compliance

athlenergys Hälfte der Compliance-Arbeit. Die Hälfte des Rechts (Korpus, Register, Methode) ist der Pack
**`compliance-eu-de`** (Plugin des Marketplace `claude-team`); dieser Ordner hält, was für athlenergy daraus
folgt, und die Prüfmittel, die gegen athlenergy laufen.

```
compliance/
  README.md          diese Datei: athlenergys Compliance-Tatsachen
  applicability/     je Register-ID: Klasse, Anforderung, Umfang, Kippt-bei, Geklärt-durch für athlenergy
  mapping/           wo jede bindende Zeile im Code landet, und die Kontrolle, die sie beobachtet
  probes/            lesende Proben gegen den lokalen Stack (über scripts/stack-env.sh)
  ledger.md          Korrekturen an Register und Anwendbarkeit, offene Fragen
```

Audits: `../../hg/compliance/audit-<datum>.md`. Lücken, die Code-Arbeit brauchen: Beads im App-Repo,
`source:compliance-audit`. Gate, von überall: `compliance-pack verify --project <dieser Ordner>`.
Verantwortlich: HG — nur er hebt einen STOP des Gates auf und entscheidet über Neubewertung, je Register-Datei.

## athlenergys Compliance-Tatsachen

- **Daten:** Gesundheitsdaten nach Art. 9 DSGVO — Zyklus, Wellness, HRV/CMJ und andere Diagnostik,
  Verletzungsakte, Physio-Notizen und -Tests — von Athletinnen und Athleten im Vereinssport, teils
  **minderjährig** (U19: Einwilligung, Sorgerecht).
- **Verantwortlicher:** ein Sportverein (kein Leistungserbringer im Gesundheitswesen); Betreuer sehen nur
  ihre Mannschaften (RLS nach Rolle **und** Mannschaft), Zyklusdaten nur mit Freigabe der Athletin.
- **Weitergabe:** einwilligungsbasiert an die VBG (`docs/vbg-einwilligung-pruefbericht.md` im App-Repo:
  19 Befunde, Rechtsgrundlage A1 offen).
- **Stand 2026-12-23:** Noch keine Anwendbarkeit nach dem Pack geschrieben. Die Anwendbarkeitsdateien
  entstehen in Compliance-Durchgängen, die HG beschließt, eine Register-Datei nach der anderen.

## Altbestand

Bis zur Aufgabe **ath-pz7.4** liegt im App-Repo unter `docs/datenschutz/` ein selbst gebautes Register
(DSGVO, BDSG mit Zitaten), der Korpus mit Prüfsummen, die Liste der Gesundheitsdaten-Tabellen
(`gesundheitsdaten.md`) und Prüfläufe (`pruefungen/2026-11-08`, `-09`). `check.mjs` prüft ihn
(`scripts/test-datenschutz-zitate.mjs`). ath-pz7.4 zieht ihn hierher um und ersetzt die eigene
Zitatprüfung durch das Gate des Packs.
