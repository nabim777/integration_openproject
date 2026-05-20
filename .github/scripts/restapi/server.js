const http = require("http");
const fs = require("fs");
const path = require("path");

const APPS_JSON_PATH = process.env.APPS_JSON_PATH;

const server = http.createServer((req, res) => {
  // API ROUTE for GET /apps.json
  if (req.url === "/apps.json" && req.method === "GET") {
    res.setHeader("Content-Type", "application/json");
    fs.readFile(APPS_JSON_PATH, "utf8", (err, data) => {
      if (err) {
        res.statusCode = 500;
        res.end(JSON.stringify({ error: "Failed to read apps.json" }));
        return;
      }
      res.end(data);
    });
    return;
  }
  else
  {
    res.statusCode = 404;
    res.end("Not found");
    return;
  }
});

server.listen(3000, () => {});