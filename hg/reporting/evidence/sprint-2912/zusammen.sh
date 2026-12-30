# loese <worktree>: Doku-Konflikte dreiwegig loesen und committen; bei Code-Konflikt anhalten
loese() { local P=$1 u; u=$(git -C $P diff --name-only --diff-filter=U); [ -z "$u" ] && return 0
 echo "$u" | sed 's/^/   Konflikt: /'; if echo "$u" | grep -qvE '^(ARCHITEKTUR\.md|docs/(aenderungen|fehlerarchiv|grosses-update)\.md)$'; then echo "   CODE, halt"; return 1; fi
 local mb; mb=$(git -C $P merge-base HEAD MERGE_HEAD); echo "$u" | tr '\n' '\0' | xargs -0 python3 /private/tmp/claude-501/s/592119311875/scratchpad/dreiwege.py $P $mb > /private/tmp/claude-501/s/592119311875/scratchpad/dw.txt || { cat /private/tmp/claude-501/s/592119311875/scratchpad/dw.txt; return 1; }
 cut -c1-300 /private/tmp/claude-501/s/592119311875/scratchpad/dw.txt; grep -lE '^(<<<<<<<|>>>>>>>)' $P/ARCHITEKTUR.md $P/docs/*.md && return 1; git -C $P add -u; git -C $P commit -q --no-edit; }
