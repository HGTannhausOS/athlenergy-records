// Wie dev-ausfall.cjs (frontend 1), Pass 2: gleiche Adresse (127.0.0.1), geschlossener Port 55399, Port 3112.
// Aufruf NUR ueber den Wrapper: scripts/stack-env.sh node <dieses Skript>
process.env.NEXT_PUBLIC_SUPABASE_URL = "http://127.0.0.1:55399";
process.chdir("/Users/lukaslue/orca/workspaces/athlenergy/ath-6h2-geraet-abmelden");
process.argv = [process.argv[0], "next", "dev", "-p", "3112"];
require("/Users/lukaslue/orca/workspaces/athlenergy/ath-6h2-geraet-abmelden/node_modules/next/dist/bin/next");
