# Implementation Plan — ath-3ch

Freigegeben an Gate A: HG, 17.12.2026 („ok leg los"). Inhalt wie vorgelegt; nach der Freigabe
festgestellte Tatsachen stehen als *Nachtrag* gekennzeichnet.

## Task
Das Basis-Team (Plugin `team` 2.0.0-rc.3) in athlenergy einrichten: Profil, Vertrag, Rollenpakete,
Befehlsregeln, Records-Repo, Beads, zwei Epics, Nachweis. Entwickler: HG (`hg`).

## Context
- `CLAUDE.md` (Stand `feat/import`): Arbeitsregeln, Leitstern, Fehlerfamilien, Datenbank, Git. Wird in
  `team/profile.md` überführt; `CLAUDE.md` wird schlank wie das physync-Beispiel (HG, 16.12.).
- Skill `release` §0: `main` live, `entwicklung` sammelt, Aufgaben-Branches von `entwicklung`. Bleibt das
  Modell; nur die Namen werden Team-Grammatik (HG, 16.12., W2).
- `docs/befunde.md` (128 Zeilen), `docs/ideen.md`, `docs/grosses-update.md`: werden nach dem Setup per
  `/team:tasklist-check migrate` nach Beads übernommen (HG: „wo immer sie sind").
- physync als Vorbild: `scripts/stack-env.sh`, `scripts/stack-status.sh`, `team/stateful-commands.json`,
  Ablage `physync-records/{physync/{developers,compliance},<dev>/…}`.
- Beobachtung physync: `team/contract.local.md` und `.claude/settings.local.json` sind Kopien und weichen
  vom Records-Original ab → hier Symlinks.
- `docs/datenschutz/` wird von `check.mjs` gelesen (test-datenschutz-zitate, test-cod-tests) und von
  `scripts/datenschutz/pruefe.mjs` beschrieben → Umzug ist eine eigene Aufgabe, nicht Teil des Setups.

## Overall goal
Eine Sitzung in einem vorbereiteten Worktree kommt als richtige Rolle hoch, kennt athlenergy aus Profil
und Paket, sieht nie einen Schlüssel, kann die lokale Supabase migrieren, und die Sperren halten.
Nichts an den Regeln aus `CLAUDE.md` geht beim Umzug ins Profil verloren.

## Schritt 0 — Basis (vor allem anderen, mit HGs OK)
1. In `feat/import` (Hauptcheckout): `node scripts/check.mjs` grün, `npx next build` ok.
2. `feat/import` → `entwicklung` mergen (`--no-ff`), `entwicklung` und `feat/import` pushen.
3. Setup-Branch `task/ath-3ch-team-setup` von `entwicklung`, im Worktree `moonjelly`
   (der Orca-Branch `HGTannhausOS/chore-team-init` auf `main` wird nicht benutzt; er hat keine Commits).

## Agent tasks

### Lead (Team-Konfiguration, kein Feature-Code)
1. `team-install --project-name athlenergy --roles frontend,backend,storage,critical,compliance`.
   *Nachtrag:* `team-install` kennt Pakete nur für diese fünf Rollen; device und docs laufen ohne
   Projektpaket (Vorlage: device „optional", docs „—"). Das device-Paket wird von Hand angelegt.
2. **`team/profile.md`** füllen:
   - Project: Absatz aus README (Next.js 14, Tailwind, Supabase, Vercel; Rollen und Geräte aus CLAUDE.md §0).
   - Team map (Tabelle unten), Lead `claude-opus-5-5 · high`.
   - Paths and branches: Code-Repo athlenergy; Records `../athlenergy-records` (relativ zum Hauptcheckout;
     Sitzungen mit `claude --add-dir ../athlenergy-records`); Pläne `../athlenergy-records/hg/implementation_plan/<id>.md`,
     Berichte `../athlenergy-records/hg/reporting/<id>.md`; Domänen `training`, `betreuung`, `physio`, `plattform`;
     Domänen-Branch `entwicklung`; geschützt `main` (Forward = großes Update, Lead auf HGs Wort) und `entwicklung`
     (Merge durch Lead nach Gate B); Hotfix von `main` nur auf HGs Wunsch; Lead pusht Task-Branches, `entwicklung`,
     `main`, Tags, Records-Repo und `refs/dolt/data`; Version und Tag nur beim großen Update, eine Zeile je
     Aufgabe in `docs/aenderungen.md`.
   - Grounding: jede Sitzung `ARCHITEKTUR.md`; vor jedem Plan `ARCHITEKTUR.md`, die Fehlerfamilie aus
     `docs/fehlerarchiv.md`, betroffene Skills (`design-system`, `ladezeit`, `statistik`, `datenschutz`, `migration`).
   - Authorities: `ARCHITEKTUR.md` (welches Modul) > Skills > `docs/design-regeln.md`; Gesetz: Pack `compliance-eu-de`.
   - Project conventions: **alle** Regeln aus `CLAUDE.md` §0–§5, sensible Daten: Gesundheitsdaten Art. 9 DSGVO
     (Zyklus, Wellness, Verletzungsakte, Physio), Minderjährige (U19), VBG-Weitergabe; Skill `datenschutz` Pflicht.
   - Role notes, Documentation rules, Device lanes (`web`), Stack env, Operational facts, Code review
     (bei erstem Einsatz), Compliance (unten).
3. **`CLAUDE.md`** schlank nach physync-Beispiel: Titel, ein Satz, `claude --add-dir ../athlenergy-records`,
   `@team/profile.md`, Beads-Block (von `bd setup claude`). Prüfung: Zuordnungstabelle im Bericht, jede
   Regel/Zeile des alten `CLAUDE.md` → Abschnitt im Profil oder Skill (mechanisch, Absatz für Absatz).
4. **Rollenpakete** `.claude/skills/athlenergy-<rolle>/SKILL.md` (Inhalt unten).
5. **`team/stateful-commands.json`**:
   - stateful: `\bsupabase (start|stop|db reset|migration up)\b`, `\bnpm (install|i|ci|uninstall)\b`,
     `\bnpx playwright install\b`, `\bnode scripts/(lokal-aufsetzen|lokal-env|seed-demo|seed-demo-teardown|gen-[a-z0-9-]+)\.mjs\b`,
     `\bdocker (stop|rm|volume rm)\b`
   - readonly: `docker ps.*`, `scripts/stack-status\.sh`
   - secret: `\bsupabase\s+status\b`, `\bprintenv\b`, `(^|[;&|]\s*)env\s*($|[;&|])`
6. **`.claude/settings.json`**: Team-Schlüssel von `team-install`; allow für `scripts/stack-env.sh`,
   `scripts/stack-status.sh`, `npx next lint`, `bd`-Lesebefehle, `compliance-pack verify*`, `compliance-pack quotes *`,
   `compliance-pack text *`, `compliance-pack path`, `compliance-pack version`; `enabledPlugins`:
   `compliance-eu-de@claude-team`. `Bash(supabase status:*)` aus `allow` entfernen. Bestehende Hooks bleiben.
7. **Records-Repo** `athlenergy-records` (eigener Branch `task/ath-3ch-team-setup`):
   ```
   README.md
   athlenergy/developers/hg/CLAUDE.local.md      Vertrag (Quelle)
   athlenergy/developers/hg/settings.local.json  ask-Regeln für git-Befehle, die main oder entwicklung nennen,
                                                 push --all/--mirror; TEAM_PROTECTED_BRANCHES nicht gesetzt
   athlenergy/compliance/{README.md,ledger.md,applicability/,mapping/,probes/}
   hg/{implementation_plan,reporting,review,compliance}/
   ```
   Im App-Checkout: `CLAUDE.local.md` = `@team/contract.local.md`; `team/contract.local.md` und
   `.claude/settings.local.json` = absolute Symlinks auf die Records-Dateien.
   **Vertrag:** `<dev>` = `hg`; Domänen alle vier; Domänen-Branch `entwicklung`; Merges nach `entwicklung`
   und `main` nur nach HGs ausdrücklichem OK in der Sitzung; HG ist Compliance-Verantwortlicher; Lane `web`.
8. **Beads**: `bd setup claude` auf dem Setup-Branch, `bd setup claude --check`; dann anlegen:
   - Epic **E1 „Web-App: Design und Performance fertig"**. Kriterium (HG, 16.12.): *Jeder Bildschirm der
     aktuellen App ist durch denselben Prozess gegangen wie der Spieler-Login und von HG abgenommen.* Kinder:
     - „CI für den Web-Stack" (GitHub Actions: check.mjs, next build, Supabase von null + Migrations- und
       Angriffstests; auf `task/**`, `entwicklung`)
     - „Migrationen automatisch einspielen" (hängt von CI ab): Secrets nur in GitHub; Dry-run + Zählabfragen
       lesend, dann HG-Klick (`workflow_dispatch`); Reihenfolge Code/Migration je Migration; Baseline: die
       echte DB kennt ihre Migrationen vermutlich nicht (HG 16.12.: „ziemlich sicher") → Schema-Abgleich, dann
       `migration repair` für die vorhandenen, bevor irgendetwas eingespielt wird
     - „Design-Skill überarbeiten und als eigenständigen Skill veröffentlichen"
     - „Datenschutz-Altbestand nach athlenergy-records; eigene Zitatprüfung durch compliance-pack ersetzen"
   - Epic **E2 „Native App (Swift/Kotlin)"**. Kind: „Besprechen: Bauweise der eigenständigen App
     (Swift/Kotlin, Expo?)", blockiert von E1.
9. `team-install --check` (nichts zu tun), `team-upgrade status` (alles aktuell).

### Team map (geht ins Profil)
| Rolle | Besitzt | Prüfungen | Modell · Aufwand |
|---|---|---|---|
| frontend | `src/app/**` ohne `*actions*.ts`, `src/components/**`, `public/**`, `tailwind.config.ts`, `docs/prototypen/**` | `node scripts/check.mjs`, `npx next build`, `npx next lint` | claude-sonnet-5-5 · high |
| backend | `src/lib/**` ohne `src/lib/supabase/**`, `src/lib/db/**`; alle `src/**/*actions*.ts`; `scripts/test-*.mjs` | `node scripts/check.mjs [filter]`, `npx tsc --noEmit` | claude-opus-5-5 · high |
| storage | `supabase/**`, `src/lib/supabase/**`, `src/lib/db/**`, Stack- und Seed-Skripte, `scripts/datenschutz/**`, `scripts/sicherheit/**`, `scripts/test-migrations.mjs` | `supabase migration up`, `supabase db reset` (lokal), `node scripts/check.mjs migrations`, über `stack-env.sh`: `angriffe.mjs`, `datenschutz/pruefe.mjs` | claude-opus-5-5 · high |
| critical | — (lesend) | `node scripts/check.mjs [filter]`, `node scripts/ladezeit/zaehle.mjs` | claude-opus-5-5 · high |
| device | — (fährt die App) | `scripts/stack-env.sh npm run dev -- -p <port>`, `node scripts/ui/pruefe.mjs`, `node scripts/ladezeit/messe-browser.mjs` | claude-haiku-5-5 · low |
| docs | `ARCHITEKTUR.md`, `README.md`, `docs/**` ohne `docs/prototypen/**` | — | claude-sonnet-5-5 · medium |
| compliance | `../athlenergy-records/athlenergy/compliance/{applicability,mapping,probes}/` | `compliance-pack verify --project …`, `compliance-pack quotes`, `compliance-pack text` | claude-opus-5-5 · high |

### Storage (eine Worker-Runde)
- `scripts/stack-env.sh <befehl>`: liest `supabase status -o env` im eigenen Prozess, exportiert
  `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_URL`;
  bricht ab, wenn die URL nicht lokal ist; gibt nichts aus.
- `scripts/stack-status.sh`: nur „up/down" und Adressen.
- `lokal-aufsetzen.mjs`, `check-supabase.mjs`, `seed-demo-teardown.mjs`: Umgebung vor `.env.local`.
- Testskript: Wrapper gibt keinen Schlüssel aus (kaputte und heile Fassung).
- `.claude/agents/ui-pruefer.md`, Skill `lokal`: `supabase status` → `scripts/stack-status.sh` (Lead).

### Critical
Review depth: standard — neue Sperren und ein Wrapper um Schlüssel.
Look at:
- `scripts/stack-env.sh` — gibt in keinem Pfad (Fehler, `set -x`, fehlende Variable) einen Schlüssel aus; nimmt keine entfernte URL.
- `team/stateful-commands.json` — `secret` trifft `supabase status` in allen Formen, aber nicht `scripts/stack-status.sh`.
- Profil gegen altes `CLAUDE.md` — keine Regel fehlt (Zuordnungstabelle).
- Symlinks — `.gitignore` deckt sie; kein `*.local.*` im Commit.

### Device check
not needed for this task.

### Documentation
README „Für die Arbeit mit Claude Code"; Skill `release` auf Team-Grammatik. Lead im Setup, da Team-Konfiguration.

## Controls per layer
- Sperren: `team-doctor` (Guard-Selbsttest) + Smoke-Test: Write, `git commit`, `bd create` aus critical-Worktree
  werden verweigert; Gegenprobe im Audit-Log.
- Schlüssel: Testskript für `stack-env.sh` mit kaputter und heiler Fassung.
- Wrapper wirkt: `scripts/stack-env.sh node -e` meldet nur „gesetzt/nicht gesetzt" je Variable.
- Migration lokal: storage spielt im Worktree `supabase migration up` ein, `test-migrations` grün.
- Regelumzug: Zuordnungstabelle altes `CLAUDE.md` → Profil, mechanisch erzeugt.
- Setup vollständig: `team-install --check`, `team-upgrade status`, `bd setup claude --check`.
- Projektprüfungen: `node scripts/check.mjs` grün auf dem Setup-Branch (inkl. `test-hooks.mjs`).

## Sequencing
Schritt 0 → Lead 1–7 → Storage → Critical → Lead 8–9 → Smoke-Test → Commits (App-Repo, Records-Repo) → Gate B → Merge nach `entwicklung`.
Nach dem Setup: `/team:tasklist-check migrate` für `befunde.md`, `ideen.md`, `grosses-update.md`.

## Acceptance criteria
- `team-doctor` ohne `fail`; Smoke-Test mit drei Verweigerungen im Audit-Log, Rolle critical.
- Kein Worker-Worktree enthält eine `.env.local`; die App startet dort nur über `stack-env.sh`.
- `supabase status` wird für Lead und Worker verweigert; `scripts/stack-status.sh` läuft.
- Jede Regel des alten `CLAUDE.md` hat einen Ort (Tabelle im Bericht).
- Beads: zwei Epics mit Kindern wie oben; Setup-Bead geschlossen erst nach Merge.
- `node scripts/check.mjs` grün auf dem Setup-Branch.
