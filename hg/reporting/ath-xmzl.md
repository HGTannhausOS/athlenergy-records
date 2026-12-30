# Bericht — ath-xmzl: Validierung: Tabelle am Handy

Plan: `../implementation_plan/ath-xmzl.md` · Sprint 2 · Freigabe HG 30.12.2026 bis 31.12. 01:00

## Dispatched
- frontend: Durchgang 1 · dispatch ctx_c7d04d3dd0d9 · worktree ath-xmzl-validierung-handy → fertig, a7f52be
- device: Runde 1, Port 3126 · dispatch ctx_f686c729d696 · worktree ath-xmzl-validierung-handy → match
- critical: Diff, light · dispatch ctx_7a187f055d36 · worktree ath-pz7-12-diff-r1 → läuft

## Findings routed

## Berichte

## Frontend report — ath-xmzl (Pass 1)

Did: `src/app/admin/monitoring/validierung/page.tsx` (einzige geänderte Datei, `git status`).
- Neue Konstante `SPALTEN`: `grid-cols-[minmax(0,1fr)_2.5rem_2.5rem_2.5rem] sm:grid-cols-[1fr_5rem_4rem_4rem_4rem]`. Kopf und Zeilen nutzen sie beide. Der Wert ab `sm` ist die alte Definition.
- Unter `sm` hat die Art keine eigene Spalte. Sie steht in der Datumzeile („Fr, 25.12.26 · Infekt“, `sm:hidden`). Die Zeile bricht dort um, statt abzuschneiden, ab `sm` gilt wieder `sm:truncate`. Die Art-Spalte (Kopf und Zeile) ist `hidden sm:block`. Der Kopf heißt unter `sm` „Athlet · Datum · Art“.
- Die drei Marker bekommen ihren Marker und Zustand in Worten: `FlagCell` hat jetzt die Prop `marker` und `role="img"` mit `aria-label` („Wellness: vorab auffällig“, „… vorab unauffällig“, „… keine Daten“, „… nicht geladen“). Vorher gab es nur ein `title` für „unbekannt“. Das sichtbare Zeichen und die Farben sind unverändert.
- Keine Regel, keine Zahl, kein Lader geändert.

Why: Plan, Abschnitt Frontend. Die festen Spalten brauchten 19 rem und standen breiter als die Karte; der Name hatte 0 px. Die Konstante verhindert, dass Kopf und Zeilen wieder auseinanderlaufen. Ich habe `sr-only` zuerst benutzt und wieder verworfen. Es ist absichtlich 1 px groß und abgeschnitten, und `scripts/ui/pruefe.mjs` zählte dadurch 9 „abgeschnittene“ Texte auf jedem Gerät, auch am Desktop. `role="img"` + `aria-label` sagt Screenreadern dasselbe, ohne dass die Messung anschlägt.

Evidence:
- **Vorher** (`pruefe.mjs --rolle trainer --seite /admin/monitoring/validierung`; die Seite hatte Zeilen, 3 Ausfälle in der Demo-Mannschaft des Trainers, nichts angelegt oder geändert). Die Messung fand den Überlauf:
  - iphone-15 (393): ueberlauf 1 (scrollWidth 436 gegen 393), ausserhalb 4. Davon ist ein Treffer die ACWR-Kopfzelle der Tabelle (rechts 424), die drei anderen sind die Kopfleiste der Seite, die mit der Seite breiter wurde.
  - ipad-quer, desktop, ipad-hoch: 0 / 0.
  - Eigene Messung der Karte (Playwright, 375 / 393): Karte endet bei 359 / 377, die letzte Marker-Spalte (ACWR) bei 381 / 381, Name 0 px breit, alle drei Namen und Datumzeilen abgeschnitten. Seite scrollWidth 424 bei 375.
  - 1180: Name 754 px, Art 851–931, Marker 939–1003 / 1011–1075 / 1083–1147.
- **Nachher** (dieselben Befehle):
  - `pruefe.mjs`: ueberlauf 0, ausserhalb 0, abgeschnitten 0, ueberlappung 0 auf allen vier Geräten (ipad-quer, desktop, iphone-15, ipad-hoch). js-Fehler 0. Tippfläche (14 / 7 / 0 / 7) und Kleinschrift 1 sind **unverändert gegenüber vorher**; sie stammen von der Seitennavigation, nicht von dieser Tabelle. axe auf ipad-quer: 1 Treffer, vorher ebenfalls 1 (nicht aus meiner Änderung untersucht).
  - 375: Seite scrollWidth 375, Karte innen 267, Name 121 px, Marker bei 206–246 / 254–294 / 302–342 (Karte endet 359), nichts abgeschnitten.
  - 393: scrollWidth 393, Name 139 px, ACWR endet bei 360 (Karte 377).
  - 1180: Geometrie wie vorher (Name 89–843, Art 851–931, Marker 939–1003 / 1011–1075 / 1083–1147), Art-Spalte sichtbar, kein Überlauf.
  - Bilder (selbst angesehen, 375 und 1180): `…/frontend/vorher-{375,393,1180}.png`, `nachher-{375,393,1180}.png` im Scratch-Ordner. Bei 375 bricht die Datumzeile von „Max Scholz“ in drei Zeilen um („Fr, 25.12.26 · / Überlastung“), und der Kopf umbricht auf zwei Zeilen. Beides ist lesbar und nichts wird abgeschnitten. Das Aussehen urteilt device.
- `node scripts/check.mjs design`: GRUEN – tsc und 2 Testskripte (27.2 s).
- `npx tsc --noEmit`: keine Ausgabe, Exit 0.
- `scripts/stack-env.sh npx next build` (Dev-Server vorher gestoppt, Port 3126 danach frei): kompiliert, 72/72 Seiten, Exit 0 (keine Fehlermeldung). `/admin/monitoring/validierung`: 972 B, First Load JS 110 kB (gleich wie `/hub`, `/trainer`; ich habe den Wert vor meiner Änderung nicht gemessen). Warnungen im Build (Edge-Runtime/`process.version` aus supabase-js, veraltete caniuse-Daten) sind nicht von mir.
- Nicht gemessen: `role="img"` mit einem echten Screenreader (nur das Attribut gesetzt); ACWR-Spalte mit Zustand „unbekannt“ (`acwrModel === null`) nicht am Bild gesehen, in der Demo-Mannschaft war das Modell lesbar; leerer Zustand der Seite nicht verändert.

Questions raised: none. Eine Beobachtung außerhalb des Auftrags, nicht angefasst: `text-gray-700` für „keine Daten“ in `FlagCell` ist sehr blass. Ich habe den Kontrast nicht gerechnet, er ist als Vermutung zu lesen (Befund-Kandidat Klasse h für den Lead). Der Marker-Satz wird bei diesem Zustand jetzt wenigstens vorgelesen.

Blockers: none

Blocked tool calls: none. (Ein Aufruf `node scripts/ui/pruefe.mjs --help` war kein Fehler der Werkzeuge: das Skript kennt kein `--help` und versuchte eine Anmeldung gegen Port 3000, der nicht läuft; es kam nur ein Verbindungsfehler, nichts geändert.)

Nebenspuren: `.lokal/ui/` (Bericht und Screenshots von `pruefe.mjs`, wie das Skript es vorsieht) und `.next/` vom Build liegen im Worktree; `git status` zeigt sie nicht (ignoriert). Mein Hilfsskript `bild.mjs` und die Bilder liegen nur im Scratch-Ordner.

## Device check — ath-xmzl
Checking: a7f52be (HEAD des Worktrees), round 1, lanes web on Headless-Tab (Chromium, macOS-Host)
Verdict: match
Steps:
  - web 1. Handy 375 px, /admin/monitoring/validierung, Rolle trainer → expected keine Querscrollung, Name, Datum, Art und WELL/HRV/ACWR in der Karte · saw scrollWidth 375; Karte mit Kopf ATHLET · DATUM · ART, WELL, HRV, ACWR; alle drei Zeilen (Bela Vogel, Max Scholz, Bruno Mayer) mit Datum, Art und drei Markern innerhalb der Karte · match · Tree: Zeilen aus dem Lesen der Seite (kein .ax-Datei gespeichert) (screenshot /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-xmzl-validierung-handy/device/device-web-1-375.png, scratch only)
  - web 2. Handy 393 px, gleiche Seite → expected wie Schritt 1 · saw scrollWidth 393; Karte mit ART-Spalte in eigener Spalte, alle drei Zeilen und Marker innerhalb der Karte · match · (screenshot /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-xmzl-validierung-handy/device/device-web-2-393.png, scratch only)
  - web 3. iPad quer 1180×820 → expected Art als eigene Spalte, alle Spalten in der Karte, Kopf über den rechten Spalten · saw Spalte ART zwischen Name und WELL, Kopf ATHLET · DATUM / ART / WELL / HRV / ACWR über den Spalten, alles innerhalb der Karte · match · (screenshot /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-xmzl-validierung-handy/device/device-web-3-ipad.png, scratch only)
  - web 4. Desktop 1440×900 → expected wie Schritt 3 · saw wie Schritt 3, Karte 1120 px breit, Spalten innerhalb · match · (screenshot /Users/lukaslue/.cache/claude-team/scratch/athlenergy/ath-xmzl-validierung-handy/device/device-web-4-desktop.png, scratch only)
  - web 5. node scripts/ui/pruefe.mjs --basis http://localhost:3126 --rolle trainer --seite /admin/monitoring/validierung → expected überlauf 0, ausserhalb 0, abgeschnitten 0 · saw iPad quer: ueberlauf 0, ausserhalb 0, abgeschnitten 0, ueberlappung 0, tippflaeche 7, kleinschrift 1, axe 1; desktop: 0/0/0/0, tippflaeche 0, kleinschrift 1; iphone-15: 0/0/0/0, tippflaeche 14, kleinschrift 1; ipad-hoch: 0/0/0/0, tippflaeche 7, kleinschrift 1; js-fehler 0 überall · match (for the three asked counts); tippflaeche/kleinschrift/axe nicht Teil der Anforderung, als Zahlen gemeldet · Bericht: .lokal/ui/bericht.json (worktree, vom Skript erzeugt)
Pending lanes: none
Blocked tool calls: none. Hinweis: Beim ersten Anmelden war noch eine Sitzung als Athletiktrainer aktiv (Konto nicht trainer); sie wurde über den Abmelden-Knopf der Seite beendet, dann per device-sign-in.sh als trainer angemeldet. Das Passwort wurde nie getippt.
Hinweise für den Lead: keine .ax-Dateien gespeichert (Baum nur gelesen, nicht in der Scratch-Datei abgelegt). Die Anzeige hat die Vorher-Zahlen nicht; Kleinschrift 1 und Tippflaechen-Zahlen am Handy stehen im Bericht, nicht als Befund dieser Aufgabe. Dev-Server gestoppt, Tab geschlossen. Die Datei .lokal/ui/bericht.json bleibt im Worktree (Skript-Ausgabe, nicht von mir gelöscht).

### Lead
Schritt 2 am Bild nachgesehen: Bei 393 px steht die Art in der Datumszeile, nicht in einer eigenen Spalte (Beschreibung im Bericht falsch, Bild und Code richtig).
