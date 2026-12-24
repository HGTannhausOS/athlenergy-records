// Zeigt, was Node bei einem ungefangenen execFileSync-Fehler druckt, wenn die Verbindung
// in der env-Option steht. Erwartet: die Marke erscheint NICHT in der Ausgabe.
// Zweiter Fall (Gegenprobe): steht die Marke im Argument, erscheint sie.
import { execFileSync } from "node:child_process";
const MARKE = "MARKE-nur-in-env-4711";
const fall = process.argv[2];
if (fall === "env") {
  execFileSync("psql", ["-qAtX", "-v", "ON_ERROR_STOP=1"], {
    input: "select 1/0;",
    env: { ...process.env, PGHOST: "127.0.0.1", PGPORT: "1", PGUSER: "x", PGPASSWORD: MARKE, PGDATABASE: "x" },
    stdio: ["pipe", "pipe", "pipe"],
  });
} else if (fall === "enoent") {
  execFileSync("psql-gibt-es-nicht", ["-qAtX"], { input: "select 1;", env: { ...process.env, PGPASSWORD: MARKE }, stdio: ["pipe", "pipe", "pipe"] });
} else {
  execFileSync("psql", [`postgresql://x:${MARKE}@127.0.0.1:1/x`, "-qAtX"], { input: "select 1;", stdio: ["pipe", "pipe", "pipe"] });
}
