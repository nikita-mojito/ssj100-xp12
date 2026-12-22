'use strict';

const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const root = __dirname;
const dataRoot = path.resolve(root, '../../../Custom Avionics/efb_data');
const args = process.argv.slice(2);
function argument(name, fallback) {
  const index = args.indexOf(`--${name}`);
  return index >= 0 && args[index + 1] ? args[index + 1] : fallback;
}
const host = argument('host', '127.0.0.1');
const port = Number(argument('port', process.env.PORT || '7100'));
const mime = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml'
};

function inside(parent, candidate) {
  return candidate === parent || candidate.startsWith(`${parent}${path.sep}`);
}

const server = http.createServer((request, response) => {
  let pathname;
  try {
    pathname = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
  } catch {
    response.writeHead(400).end('Bad request');
    return;
  }
  const isData = pathname === '/data' || pathname.startsWith('/data/');
  const relative = isData ? pathname.slice(6) : pathname === '/' ? 'index.html' : pathname.slice(1);
  const base = isData ? dataRoot : root;
  const file = path.resolve(base, relative);
  if (!inside(base, file)) {
    response.writeHead(403).end('Forbidden');
    return;
  }
  fs.stat(file, (error, stat) => {
    if (error || !stat.isFile()) {
      response.writeHead(404).end('Not found');
      return;
    }
    response.writeHead(200, {
      'Content-Type': mime[path.extname(file)] || 'application/octet-stream',
      'Cache-Control': 'no-store'
    });
    if (request.method === 'HEAD') response.end();
    else fs.createReadStream(file).pipe(response);
  });
});
server.listen(port, host, () => console.log(`iLabs SSJ preview: http://${host}:${port}/`));
