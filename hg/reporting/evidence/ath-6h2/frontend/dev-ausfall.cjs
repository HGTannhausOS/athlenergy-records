// Startet `next dev` so, als waere der Anmeldedienst nicht erreichbar: gleiche Adresse (127.0.0.1),
// aber ein geschlossener Port. Aufruf NUR ueber den Wrapper (er setzt die Schluessel, ohne sie zu zeigen):
//   scripts/stack-env.sh node <dieses Skript>
// Der Wrapper setzt NEXT_PUBLIC_SUPABASE_URL auf den lokalen Stack; hier wird sie fuer diesen Prozess
// ueberschrieben, bevor Next sie liest.
process.env.NEXT_PUBLIC_SUPABASE_URL = "http://127.0.0.1:55398";
process.chdir("/Users/lukaslue/orca/workspaces/athlenergy/ath-6h2-geraet-abmelden");
process.argv = [process.argv[0], "next", "dev", "-p", "3112"];
require("/Users/lukaslue/orca/workspaces/athlenergy/ath-6h2-geraet-abmelden/node_modules/next/dist/bin/next");
