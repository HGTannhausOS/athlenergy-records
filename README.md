# athlenergy-records

Private Ablage neben dem App-Repo `athlenergy` (Geschwister-Checkout `../athlenergy-records`, relativ zum
Hauptcheckout). Was die App zum Laufen nicht braucht, aber das Team zum Arbeiten: Pläne, Berichte, Reviews,
Compliance, und die persönlichen Dateien der Entwickler.

```
athlenergy/
  developers/<dev>/CLAUDE.local.md       Entwicklervertrag (Quelle; im App-Checkout als
                                         team/contract.local.md verlinkt, CLAUDE.local.md importiert ihn)
  developers/<dev>/settings.local.json   persönliche Rechte (im App-Checkout als .claude/settings.local.json verlinkt)
  compliance/                            athlenergys Hälfte der Compliance (Pack compliance-eu-de)
<dev>/
  implementation_plan/<bead-id>.md       Plan je Aufgabe (Gate A)
  reporting/<bead-id>.md                 Bericht je Aufgabe (alle Durchgänge, wörtlich)
  review/                                Codebase-Reviews
  compliance/audit-<datum>.md            Compliance-Audits
```

Die persönlichen Dateien sind **Symlinks, keine Kopien**: Bei physync sind die Kopien im Code-Repo
vom Original abgewichen. Einrichten in einem App-Checkout (Beispiel HG):

```bash
R=/Users/lukaslue/.localgit/athlenergy-records/athlenergy/developers/hg
ln -sf $R/CLAUDE.local.md team/contract.local.md
ln -sf $R/settings.local.json .claude/settings.local.json
```

Der Lead des Teams committet hier, auf `task/<bead-id>-…`-Branches wie im App-Repo. Status von Aufgaben
steht in Beads (im App-Repo), nicht hier.
