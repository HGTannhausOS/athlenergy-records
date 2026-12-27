# athlenergy — compliance

athlenergys Hälfte der Compliance-Arbeit. Die Hälfte des Rechts (Korpus, Register, Methode) ist der Pack
**`compliance-eu-de`** (Plugin des Marketplace `claude-team`); dieser Ordner hält, was für athlenergy daraus
folgt, und die Prüfmittel, die gegen athlenergy laufen.

```
compliance/
  README.md          diese Datei: athlenergys Compliance-Tatsachen
  applicability/     je Register-ID: Class, Demands, Scope, Flips-on, Settled-by für athlenergy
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
- **Verantwortlicher:** Annahme: ein Sportverein, kein Leistungserbringer im Gesundheitswesen. **Offen: Frage 01**
  (`ledger.md`).
- **Zugriff:** Betreuer sehen nur ihre Mannschaften (RLS nach Rolle **und** Mannschaft). Einzelheiten zum Zyklus nur
  mit Freigabe der Athletin; ob die Zyklus-Ampel ohne Freigabe zulässig ist, ist **offen: Frage 08**.
- **Weitergabe:** einwilligungsbasiert an die VBG (`docs/vbg-einwilligung-pruefbericht.md` im App-Repo:
  19 Befunde, Rechtsgrundlage A1 offen).
- **Stand 2026-12-27:** DSGVO (229 Einträge) und BDSG (75) sind eingeordnet, die übrigen Register des Packs
  noch nicht. Prüfen: `compliance-pack verify` und im App-Repo `scripts/datenschutz/pruefe-anwendbarkeit.mjs`.
  Die Anwendbarkeitsdateien entstehen in Compliance-Durchgängen, die HG beschließt, eine Register-Datei nach der anderen.

## Altbestand

`altbestand/` ist der eingefrorene Stand von `docs/datenschutz/` aus dem App-Repo (a58282d, übernommen am 27.12.2026,
ath-pz7.4, Prüfsummen verglichen): selbst gebautes Register, Korpus, Prüfläufe vom 08. und 09.11.2026. Er wird nicht
mehr geändert. Gültig sind das Register des Packs und `applicability/`; die **gültige** Liste der Tabellen mit
Gesundheitsdaten liegt im App-Repo (`docs/datenschutz/gesundheitsdaten.md`), nicht hier.
