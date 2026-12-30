# ath-2su — Datum der Einheit: drei Reste (mit ath-9rw)

Freigabe: HG 30.12.2026, Nachtdialog („mit allen Kleinigkeiten tasks weitermachen“): bauen und prüfen, kein Merge ohne Ja. Keine eigene Planprüfung (HG 30.12.: kleine Korrekturen), die Prüfung des Codes bleibt.
Branch: `task/ath-2su-datum-reste` · Basis: `entwicklung` a49c9bb · Domäne: training

## Ist (am Quelltext gelesen, a49c9bb)
- `src/app/training/actions.ts`, `datumSichern`: Beim Wochentags-Plan setzt `update({ logged_date: heute }).eq("id", dayId)` ohne Bedingung; geprüft wird nur der vorher gelesene Wert.
- `coreSave`, `catch`: Antwortet die Freigabe des Datums nicht, nennt die Meldung „Datum der Einheit sichern“ als erledigt, obwohl offen ist, ob es noch steht.
- Kommentar an `neuZeichnenAusser`: „Jede Absage (`ok: false`) kommt vor dem ersten Schreiben“ steht nur dort, kein Test hält es.
- `setWarmupDone`: prüft Form und Startsperre, nicht die Datumsregel (`pruefeDatumDerEinheit`). Ein Haken landet unter einem Datum, unter dem die Einheit nicht steht. Der Schreibfehler geht roh an die Seite.
- ath-1wj ist seit ath-9bs behoben und geschlossen.

## Backend
1. `datumSichern`: nur setzen, solange leer (`.is("logged_date", null)`). 0 Zeilen heißt: ein anderer hat es gesetzt; das ist kein Fehler.
2. Freigabe ohne Antwort: Die Meldung behauptet weder „gesichert“ noch „nicht gesichert“.
3. Test mit Gegenprobe: Nach dem ersten Schreiben gibt `speichereTag` kein `ok: false` mehr zurück.
4. `setWarmupDone` fragt `pruefeDatumDerEinheit` mit dem gelesenen Tag und Plan, mit einem Satz, der zum Haken passt; feste Sätze statt roher Datenbankmeldung.

## Nicht dabei
- Haken unter heute, danach Speichern unter gestern (Wunschdatum): Der Haken bliebe unter heute. Als Grenze benennen.
- ath-cx4 (M, zwei Geräte und ein Fehler): bleibt liegen.

## Sichtbar
Nur im Fehlerfall: ein Satz beim Warm-up-Haken unter einem Datum, das nicht mehr gilt.

## Prüfung
`node scripts/check.mjs` mit `einheit-datum`, `plan-zugang`, `konto`; Diff-Review; voller Test und Build durch den Lead. Browser durch den Lead: Warm-up-Haken im Normalfall (Wochentags- und Einheiten-Plan), Speichern im Normalfall.
