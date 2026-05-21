const http = require("http");
const fs = require("fs");
const path = require("path");

const APPS_JSON_PATH = process.env.APPS_JSON_PATH;
const ARCHIEVE_FILE_PATH = process.env.ARCHIEVE_FILE_PATH;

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
  // API ROUTE for GET /download/integration
  if (req.url === "/download/integration_openproject.tar.gz" && req.method === "GET") {
    const filename = path.basename(ARCHIEVE_FILE_PATH);
    
    fs.stat(ARCHIEVE_FILE_PATH, (statErr, stats) => {
      if (statErr || !stats.isFile()) {
        res.statusCode = 404;
        res.end(JSON.stringify({ error: "File not found" }));
        return;
      }

      res.setHeader("Content-Type", "application/octet-stream");
      res.setHeader("Content-Disposition", `attachment; filename="${filename}"`);
      res.setHeader("Content-Length", stats.size);

      const fileStream = fs.createReadStream(ARCHIEVE_FILE_PATH);
      fileStream.on("error", () => {
        res.statusCode = 500;
        res.end(JSON.stringify({ error: "Failed to download file" }));
      });

      fileStream.pipe(res);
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