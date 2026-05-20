const http = require("http");
const fs = require("fs");

const server = http.createServer((req, res) => {

  // FILE DOWNLOAD
  if (req.url === "/file") {
    fs.createReadStream("./test.txt").pipe(res);
    return;
  }

  // API ROUTE
  if (req.url === "/api" && req.method === "GET") {
    res.setHeader("Content-Type", "application/json");
    res.end(JSON.stringify({ message: "Hello world" }));
    return;
  }

  // DEFAULT
  res.statusCode = 404;
  res.end("Not found");
});

server.listen(3000, () => {
  console.log("Running on http://localhost:3000");
});