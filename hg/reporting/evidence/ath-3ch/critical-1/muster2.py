#!/usr/bin/env python3
# Vorschlag fuer secret-Muster #1 (critical, ath-3ch Runde 1), gegen dieselben Faelle wie muster.py.
# Befehlsnamen zusammengesetzt, damit dieser Quelltext selbst keinen enthaelt.
import re
S, T = "supa" + "base", "sta" + "tus"
vorschlag = re.compile(r"\b" + S + r"\b[^\n;&|]*\s" + T + r"\b")
soll = {
    "plain": f"{S} {T}", "env": f"{S} {T} -o env", "npx": f"npx {S} {T}",
    "npx@latest": f"npx {S}@latest {T}", "absolut": f"/opt/homebrew/bin/{S} {T}",
    "workdir-davor": f"{S} --workdir . {T}", "debug-davor": f"{S} --debug {T}",
    "output-davor": f"{S} -o env {T}", "cd-und": f"cd x && {S} {T}", "tab": f"{S}\t{T}",
}
nicht = {
    "stack-status": "scripts/stack-status.sh", "bash stack-status": "bash scripts/stack-status.sh",
    "git status danach": f"grep -rn {S} docs/ ; git {T}", "git status pipe": f"grep {S} x | git {T}",
    "migration up": f"{S} migration up",
}
for name, cmd in soll.items():
    print(f"soll  {name:20s} -> {'Treffer' if vorschlag.search(cmd) else 'VERFEHLT'}")
for name, cmd in nicht.items():
    print(f"nicht {name:20s} -> {'FALSCHER TREFFER' if vorschlag.search(cmd) else 'kein Treffer'}")
