const http = require("http");
const fs = require("fs");

const server = http.createServer((req, res) => {
  // API ROUTE
  if (req.url === "/apps.json" && req.method === "GET") {
    res.setHeader("Content-Type", "application/json");
    res.end(fs.readFileSync("./apps.json"));
    return;
  }
  // DEFAULT
  else {
    res.statusCode = 404;
    res.end("Not found");
    return;
  }
});

server.listen(3000, () => {
  console.log("Running on http://localhost:3000");
});