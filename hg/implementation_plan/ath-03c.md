# Plan: ath-03c — Falsche und rohe Meldungen (mit ath-eik, ath-aap, ath-6aw)

Bead: ath-03c, dazu ath-eik, ath-aap (Punkt 1 und 3), ath-6aw · Branch: `task/ath-03c-meldungen` · Basis: entwicklung a49c9bb
Freigabe: HG 30.12. (Nacht): „mit allen Kleinigkeiten tasks weitermachen“. Bauen und prüfen ja, **Merge nur nach HGs Ja.** Kein eigener Plan-Review; der Diff wird geprüft.

## Lösung
### Backend
1. **ath-03c** `admin/progress/vbg/consent-actions.ts`: `grantConsent` und `revokeByToken` geben einer Person ohne Anmeldung nie `error.message`, sondern einen festen Satz; die rohe Meldung geht auch nicht ins Protokoll, wenn sie Werte tragen kann (nur Tabelle und festes Wort). Kein Token, kein Name im Protokoll.
2. **ath-eik** `akte/actions.ts`: `markUebergabeRead` zählt die geänderten Zeilen; bei 0 kein Erfolg, sondern ein Satz.
3. **ath-aap (1)** `getSupersededAfter` ist keine exportierte Server-Aktion mehr, sondern steht in einem Server-Modul. Alle Aufrufer umstellen.
4. **ath-6aw** `lib/auth.ts`: ein Konto ohne Profilzeile läuft nicht mehr zwischen `/` und `/login`. Vorschlag `/expired`; zuerst prüfen, dass `/expired` für dieses Konto selbst keine Schleife ergibt und einen Weg zum Abmelden bietet.
Je Punkt Test mit Gegenprobe. Vor jeder neuen Regel `ARCHITEKTUR.md`.
### Frontend
- Einwilligungsseite über den Link: verlorene Antwort heißt „Ergebnis unbekannt“ (`lib/aktionsAntwort`, vorhandener Satz), nicht „gescheitert“ und nicht Erfolg.
- `app/page.tsx`: ath-6aw nachziehen, ungelesenes `active` entfernen (ath-aap 3).
- Anzeige des neuen Satzes bei der Übergabe.
### Device check
Lanes: web, Port 3125: Einwilligung über den Link im Normalfall, Übergabe als gelesen markieren, Startseite je Rolle.
### Documentation
`ARCHITEKTUR.md`, `docs/aenderungen.md`, `docs/fehlerarchiv.md`, `docs/grosses-update.md` (nur Code, keine Migration).

## Nicht dabei
ath-aap (2), `getEnabledMethods`: gehört zu ath-b1qr, das auf ath-9i8e aufbaut.

## Was sich sichtbar ändert
Nur im Fehlerfall: verständlicher Satz statt roher Datenbankmeldung, „Ergebnis unbekannt“ bei verlorener Antwort, Absage statt falschem Erfolg bei der Übergabe.
