import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const fixtureConfig = JSON.parse(
  fs.readFileSync(path.join(__dirname, 'fixture.json'), 'utf8'),
);

const PORT = Number(process.env.FIXTURE_PORT ?? '8090');

function sendJson(res, statusCode, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(body),
    'Cache-Control': 'no-store',
  });
  res.end(body);
}

const server = http.createServer((req, res) => {
  const reqUrl = new URL(req.url ?? '/', `http://127.0.0.1:${PORT}`);

  if (req.method === 'GET' && reqUrl.pathname === '/health') {
    return sendJson(res, 200, {
      status: 'ok',
      service: fixtureConfig.service,
      fixture_version: fixtureConfig.fixture_version,
      data_version: fixtureConfig.data_version,
    });
  }

  if (req.method === 'GET' && reqUrl.pathname === '/api/technical-probe') {
    const variant = reqUrl.searchParams.get('variant') ?? 'ok';
    const entry = fixtureConfig.variants[variant];

    if (!entry) {
      return sendJson(res, 400, {
        error: 'unknown_variant',
        variant,
      });
    }

    return sendJson(res, 200, {
      service: fixtureConfig.service,
      fixture_version: fixtureConfig.fixture_version,
      data_version: fixtureConfig.data_version,
      variant,
      probe_status: entry.probe_status,
      observed_value: entry.observed_value,
      observed_at: new Date().toISOString(),
    });
  }

  return sendJson(res, 404, { error: 'not_found' });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(
    `[asvp-fixture] listening on 0.0.0.0:${PORT} (version ${fixtureConfig.fixture_version})`,
  );
});
