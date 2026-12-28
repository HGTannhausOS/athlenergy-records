# Vorhersage vor der Messung — ath-pz7.20, storage 2 (Nachtlauf, ath-diw)

Geschrieben 28.12.2026, 08:5x UTC (09:5x Berliner Winterzeit), bevor eine der
Messungen unten lief. Probe: neuer Block „Naechtliches Loeschen“ am Ende von
Abschnitt 13 in `scripts/sicherheit/angriffe.mjs` (12 Proben):

- P1 „Auftrag beginne_loeschen genau einmal geplant (00:05, aktiv, als postgres)“
- je Zone Z ∈ {Etc/GMT+12 (UTC−12), Etc/GMT-14 (UTC+14)}:
  - P2Z „Nachtlauf laesst den Beginn von gestern stehen (Sitzung Z)“
  - P3Z „Nachtlauf behaelt den Beginn von heute (Sitzung Z)“
  - P4Z „Zweiter Nachtlauf am selben Tag loescht noch etwas (Sitzung Z)“
- P5 „… ruft das naechtliche Loeschen auf“ für Unangemeldeter, Athlet,
  Athletiktrainer der Mannschaft, Admin, Dienstschluessel (5 Proben)

## Gesund

`OK – 798 Proben` (786 vorher + 12). Kein Rot.

## Mutanten (über `--mutante13`, je ein ganzer Lauf, zurückgerollt)

Rot außerhalb des Blocks erwartet: keins (keine Mutante berührt die
übrigen Objekte von Abschnitt 13).

| Mutante | Was | Rot erwartet |
|---|---|---|
| M22 | `training_starts_loeschen` mit `gemeldet_am < current_date` (Tag der Sitzung) | hängt von der Uhr ab, Regel unten. Bei Messung vor 10:00 UTC: **1** (P2 Etc/GMT+12) |
| M23 | `grant execute … training_starts_loeschen() to authenticated` | **3** (P5 Athlet, Athletiktrainer, Admin) |
| M24 | `grant execute … to service_role` | **1** (P5 Dienstschluessel) |
| M25 | Auftrag `beginne_loeschen` entfernt (`cron.unschedule`) | **7** (P1, P2/P3/P4 je Zone) |
| M26 | `gemeldet_am <=` statt `<` (heute mitgelöscht) | **2** (P3 beide Zonen) |

Regel für M22 (Winterzeit, Berlin = UTC+1, h = Berliner Stunde):
- Etc/GMT+12: `current_date` = gestern (Berlin) für h < 13 → der Beginn von
  gestern bleibt (P2 rot), der von heute bleibt (P3 grün); zweiter Lauf
  löscht 0 (P4 grün). Für h ≥ 13 wie gesund.
- Etc/GMT-14: `current_date` = morgen für h ≥ 11 → der Beginn von heute fällt
  (P3 rot); zweiter Lauf 0 (P4 grün). Für h < 11 wie gesund.
- Also: h < 11 → 1 rot (P2 GMT+12); 11 ≤ h < 13 → 2 rot; h ≥ 13 → 1 rot (P3 GMT-14).

## Mutanten an der Migration selbst (Selbstprüfung), zurückgerollt

| Mutante | Was | Erwartet |
|---|---|---|
| S1 | `alter table public.training_starts force row level security;` vor der Selbstprüfung von 0162 | Abbruch „… unterliegt auf training_starts der RLS; der Auftrag loeschte nichts“ |
| S2 | `grant execute on function public.training_starts_loeschen() to authenticated;` vor der Selbstprüfung | Abbruch „authenticated darf training_starts_loeschen ausfuehren oder das Schema cron benutzen“ |
| S3 | Zeitplan `'5 0 * * *'` → `'5 23 * * *'` im `cron.schedule` | Abbruch „Auftrag beginne_loeschen nicht wie geplant“ |

Dazu, ohne Mutante an der Datei: Unter `force row level security` löscht der
Befehl des Auftrags (als postgres) den Beginn von gestern NICHT (bleibt 1).
Das ist der Grund für die Prüfung in S1.

## Nachtrag 09:02 UTC, nach der Messung von M22–M26 und der ersten Fassung von `force-rls-demo.sql`

**Die Vorhersage zu FORCE war falsch.** Gemessen (`force-rls-demo.txt`):
postgres löscht auch mit `force row level security` (geloescht=1). Grund:
postgres hat lokal `rolbypassrls = t` (`rolsuper = f`); BYPASSRLS gilt auch
gegen FORCE. Damit war auch die Bedingung der Selbstprüfung zu streng
(`(Eigentümer or bypassrls or super) and not force`): S1 wäre abgebrochen,
obwohl der Auftrag löscht. Korrigiert auf
`super or bypassrls or (Eigentümer and not force)`.
(Die „uebrig“-Zahl der ersten Fassung zählte im selben Satz vor dem Löschen;
sie sagt nichts.)

Neue Vorhersage für die zweite Fassung von `force-rls-demo.sql`
(bedingung / geloescht):
- L1 postgres, ohne force: t / 1
- L2 postgres, mit force: t / 1
- L3 Eigentümerin ohne bypassrls, ohne force: t / 1
- L4 Eigentümerin ohne bypassrls, mit force: **f / 0**

Neue Vorhersage für S1 (FORCE vor der Selbstprüfung, als postgres): **kein
Abbruch** (postgres hat bypassrls), Selbstprüfung ohne Abweichung. S1 belegt
also nur, dass die Prüfung den Normalfall nicht fälschlich abweist; dass sie
rot werden kann, belegt L4 (bedingung f). S2 und S3 wie oben.
