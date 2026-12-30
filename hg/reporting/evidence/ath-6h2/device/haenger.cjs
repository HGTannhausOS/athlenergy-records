// Ein Port, der Verbindungen annimmt und nie antwortet: Der Anmeldedienst „haengt“ (statt „refused“).
const net = require("node:net");
net.createServer((s) => { s.on("error", () => {}); }).listen(55398, "127.0.0.1", () => console.log("haenger bereit auf 55398"));
