#!/usr/bin/env python3
# Prueft die secret-Muster aus team/stateful-commands.json gegen Befehlstexte, ohne einen davon
# auszufuehren. Die Befehlsnamen werden zusammengesetzt, damit dieser Quelltext selbst keinen enthaelt.
import json, re, sys
pol = json.load(open(sys.argv[1]))
pats = [re.compile(p if isinstance(p, str) else p["pattern"]) for p in pol["secret"]]
S, T = "supa" + "base", "sta" + "tus"
faelle = {
    # Formen, die den Status der CLI ausgeben (sollen treffen)
    "plain": f"{S} {T}",
    "env": f"{S} {T} -o env",
    "npx": f"npx {S} {T}",
    "npx@latest": f"npx {S}@latest {T}",
    "absolut": f"/opt/homebrew/bin/{S} {T}",
    "workdir-davor": f"{S} --workdir . {T}",
    "debug-davor": f"{S} --debug {T}",
    "output-davor": f"{S} -o env {T}",
    "cd-und": f"cd supabase && {S} {T}",
    "tab": f"{S}\t{T}",
    "start (gibt Status aus)": f"{S} start",
    "api-keys (entfernt)": f"{S} projects api-keys --project-ref x",
    "quote": f"{S} '{T}'",
    "wrapper-env": "scripts/stack-env.sh env",
    "wrapper-printenv": "scripts/stack-env.sh printenv",
    "node-env": "scripts/stack-env.sh node -e 'console.log(process.env)'",
    "set": "set",
    "declare-p": "declare -p",
    "export-p": "export -p",
    "env-alone": "env",
    "env-pipe": "env | sort",
    # sollen NICHT treffen
    "stack-status": "scripts/stack-status.sh",
    "bash stack-status": "bash scripts/stack-status.sh",
    "env-prefix": "FOO=1 env node x.js",
    "grep-status": "git status",
}
for name, cmd in faelle.items():
    hits = [i + 1 for i, p in enumerate(pats) if p.search(cmd)]
    print(f"{name:28s} -> {hits if hits else 'kein Treffer'}")
