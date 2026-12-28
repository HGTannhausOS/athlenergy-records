# Vorhersage 0168 (geschrieben vor der Migration, 28.12.2026)

Basislinie: basislinie-vor-0168.json (HTTP, Wegwerfkonten, 8 Endpunkte, vor 0168).

## Nach 0168 (Einstellung geladen)

- admin, athletic_trainer, trainer, physio, player, aktiv: jeder Endpunkt wie Basislinie (Status, Code, Zeilen).
- ohne_profil: wie Basislinie (200, 0 Zeilen; POST 403 42501).
- service_role: wie Basislinie (Funktion: auth.uid() null, keine Zeile, kein Fehler).
- jede Rolle deaktiviert: an allen 8 Endpunkten 403, Code PT403, auch Wurzelpfad und graphql
  (Unsicher: ob PostgREST die Funktion am Wurzelpfad ruft; Doku nicht im Volltext gelesen.)
- wieder aktiviert, dasselbe Token: wie Basislinie.
- anon: kein Ausführrecht → Fehler an der Funktion. Erwartet 401, Code 42501 an allen Endpunkten.
  Tabellen-Endpunkte damit gleich der Basislinie (dort schon 401 42501 an der Tabelle),
  **Wurzelpfad und graphql ändern sich: 200 → 401 42501** (wenn die Funktion dort läuft).
  HEAD anon: 401 ohne Rumpf wie vorher.
- Rolle, unter der die Funktion läuft: die Rolle der Anfrage (anon ohne Recht → 42501). Wenn
  anon 200 bekommt, läuft sie nicht als Anfragerolle oder nicht bei anon.

## Mutanten (je ein Lauf, danach heile Fassung, über HTTP geprüft)

1. Einstellung weg (reset + notify): deaktivierte Token lesen → Probe rot an „genau 403 PT403“ (40 Zeilen).
2. Funktion wirft nie: wie 1, rot an „genau 403 PT403“.
3. Funktion wirft für alle: Stand A rot an „kein PT403“ für alle Konten inkl. service_role.
   anon: bleibt 401 42501 (kein Recht vor dem Wurf).
4. service_role ohne Ausführrecht: rot an „A service_role …“ (401/403 42501 statt 200), Basislinie.

## Zusatzzeit

Geschätzt, ungeprüft: unter 1 ms je Anfrage (eine Suche über den Primärschlüssel). Gemessen wird
der Median von GET über HTTP mit und ohne Einstellung, abwechselnd.

## auth.getUser() mit gesperrtem Konto, gültigem Token

Geschätzt, ungeprüft: GoTrue prüft bei /user die Sperre (banned_until) → Fehler 403
„user_banned“ oder ähnlich; supabase-js liefert dann user null und einen AuthApiError.
