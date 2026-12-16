import crypto from 'node:crypto';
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
const MAX_SCENARIOS = 500;

/** @type {Map<string, any>} */
const couponScenarios = new Map();
/** @type {Map<string, any>} */
const reservationScenarios = new Map();

function trimOldestEntries(store) {
  while (store.size >= MAX_SCENARIOS) {
    const oldestKey = store.keys().next().value;
    if (oldestKey === undefined) {
      break;
    }
    store.delete(oldestKey);
  }
}

function sendJson(res, statusCode, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(body),
    'Cache-Control': 'no-store',
  });
  res.end(body);
}

function readJsonBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    req.on('data', (chunk) => chunks.push(chunk));
    req.on('end', () => {
      if (chunks.length === 0) {
        resolve({});
        return;
      }
      try {
        const raw = Buffer.concat(chunks).toString('utf8');
        resolve(raw.trim() === '' ? {} : JSON.parse(raw));
      } catch (err) {
        reject(err);
      }
    });
    req.on('error', reject);
  });
}

function handleCouponRoutes(req, res, pathname, body) {
  if (req.method === 'POST' && pathname === '/api/coupon/scenarios') {
    const variant = typeof body.variant === 'string' ? body.variant : 'control_ok';
    const allowed = fixtureConfig.coupon.variants;
    if (!allowed.includes(variant)) {
      return sendJson(res, 400, {
        error: 'unknown_variant',
        variant,
      });
    }

    if (variant === 'unavailable') {
      return sendJson(res, 503, {
        error: 'fixture_unavailable',
        message: 'Preparación del fixture del cupón interrumpida (variante unavailable).',
      });
    }

    trimOldestEntries(couponScenarios);
    const scenarioId = crypto.randomUUID();
    const scenario = {
      scenario_id: scenarioId,
      variant,
      order_id: typeof body.order_id === 'string' && body.order_id !== '' ? body.order_id : fixtureConfig.coupon.order_id,
      status: 'open',
      eligible: true,
      initial_total_ars: fixtureConfig.coupon.initial_total_ars,
      total_ars: fixtureConfig.coupon.initial_total_ars,
      discount_ars: fixtureConfig.coupon.discount_ars,
      coupon_code: typeof body.coupon_code === 'string' && body.coupon_code !== '' ? body.coupon_code : fixtureConfig.coupon.coupon_code,
      actor: typeof body.actor === 'string' && body.actor !== '' ? body.actor : fixtureConfig.coupon.actor,
      attempts: 0,
      applied: false,
      corruptNextRead: false,
    };
    couponScenarios.set(scenarioId, scenario);

    return sendJson(res, 201, {
      scenario_id: scenario.scenario_id,
      variant: scenario.variant,
      order_id: scenario.order_id,
      status: scenario.status,
      eligible: scenario.eligible,
      initial_total_ars: scenario.initial_total_ars,
      total_ars: scenario.total_ars,
      discount_ars: scenario.discount_ars,
      coupon_code: scenario.coupon_code,
      actor: scenario.actor,
      fixture_version: fixtureConfig.fixture_version,
      data_version: fixtureConfig.data_version,
    });
  }

  const applyMatch = pathname.match(/^\/api\/coupon\/scenarios\/([^/]+)\/apply$/);
  if (req.method === 'POST' && applyMatch) {
    const scenario = couponScenarios.get(applyMatch[1]);
    if (!scenario) {
      return sendJson(res, 404, { error: 'scenario_not_found' });
    }

    scenario.attempts += 1;
    const couponCode = typeof body.coupon_code === 'string' && body.coupon_code !== '' ? body.coupon_code : scenario.coupon_code;
    const actor = typeof body.actor === 'string' && body.actor !== '' ? body.actor : scenario.actor;

    if (scenario.attempts === 1) {
      if (scenario.variant === 'first_apply_rejected') {
        return sendJson(res, 409, {
          scenario_id: scenario.scenario_id,
          order_id: scenario.order_id,
          coupon_code: couponCode,
          actor,
          attempt_number: scenario.attempts,
          business_result: 'rejected',
          reason: 'El primer intento fue rechazado por defecto sembrado',
          captured_at: new Date().toISOString(),
          fixture_version: fixtureConfig.fixture_version,
          data_version: fixtureConfig.data_version,
        });
      }

      scenario.applied = true;
      scenario.total_ars = scenario.initial_total_ars - scenario.discount_ars;
      return sendJson(res, 200, {
        scenario_id: scenario.scenario_id,
        order_id: scenario.order_id,
        coupon_code: couponCode,
        actor,
        attempt_number: scenario.attempts,
        business_result: 'accepted',
        reason: 'Cupón aplicado por primera vez',
        captured_at: new Date().toISOString(),
        fixture_version: fixtureConfig.fixture_version,
        data_version: fixtureConfig.data_version,
      });
    }

    if (scenario.variant === 'defect_side_effect') {
      scenario.total_ars = scenario.total_ars - scenario.discount_ars;
    } else if (scenario.variant === 'missing_final_read') {
      scenario.corruptNextRead = true;
    }

    return sendJson(res, 409, {
      scenario_id: scenario.scenario_id,
      order_id: scenario.order_id,
      coupon_code: couponCode,
      actor,
      attempt_number: scenario.attempts,
      business_result: 'rejected',
      reason: 'El cupón ya fue utilizado en este pedido',
      captured_at: new Date().toISOString(),
      fixture_version: fixtureConfig.fixture_version,
      data_version: fixtureConfig.data_version,
    });
  }

  const orderMatch = pathname.match(/^\/api\/coupon\/scenarios\/([^/]+)\/order$/);
  if (req.method === 'GET' && orderMatch) {
    const scenario = couponScenarios.get(orderMatch[1]);
    if (!scenario) {
      return sendJson(res, 404, { error: 'scenario_not_found' });
    }

    if (scenario.corruptNextRead) {
      return sendJson(res, 200, {
        scenario_id: scenario.scenario_id,
        order_id: scenario.order_id,
        status: scenario.status,
        total_ars: null,
        currency: 'ARS',
        read_incomplete: true,
        captured_at: new Date().toISOString(),
      });
    }

    return sendJson(res, 200, {
      scenario_id: scenario.scenario_id,
      order_id: scenario.order_id,
      status: scenario.status,
      total_ars: scenario.total_ars,
      currency: 'ARS',
      read_incomplete: false,
      captured_at: new Date().toISOString(),
    });
  }

  return null;
}

function handleReservationRoutes(req, res, pathname, body) {
  if (req.method === 'POST' && pathname === '/api/reservations/scenarios') {
    const variant = typeof body.variant === 'string' ? body.variant : 'control';
    const allowed = fixtureConfig.reservations.variants;
    if (!allowed.includes(variant)) {
      return sendJson(res, 400, { error: 'unknown_variant', variant });
    }

    if (variant === 'indisponible') {
      return sendJson(res, 503, {
        error: 'fixture_unavailable',
        message: 'preparación interrumpida deliberadamente',
      });
    }

    trimOldestEntries(reservationScenarios);
    const scenarioId = crypto.randomUUID();
    const scenario = {
      scenario_id: scenarioId,
      variant,
      stock: fixtureConfig.reservations.initial_plazas,
      processed: false,
    };
    reservationScenarios.set(scenarioId, scenario);

    return sendJson(res, 201, {
      scenario_id: scenario.scenario_id,
      variant: scenario.variant,
      initial_plazas: scenario.stock,
      fixture_version: fixtureConfig.fixture_version,
      data_version: fixtureConfig.data_version,
    });
  }

  const availMatch = pathname.match(/^\/api\/reservations\/scenarios\/([^/]+)\/availability$/);
  if (req.method === 'GET' && availMatch) {
    const scenario = reservationScenarios.get(availMatch[1]);
    if (!scenario) {
      return sendJson(res, 404, { error: 'scenario_not_found' });
    }

    if (scenario.variant === 'lectura_parcial' && scenario.processed) {
      return sendJson(res, 200, { plazas: null });
    }

    return sendJson(res, 200, { plazas: scenario.stock });
  }

  const bookingMatch = pathname.match(/^\/api\/reservations\/scenarios\/([^/]+)\/bookings$/);
  if (req.method === 'POST' && bookingMatch) {
    const scenario = reservationScenarios.get(bookingMatch[1]);
    if (!scenario) {
      return sendJson(res, 404, { error: 'scenario_not_found' });
    }

    const n = Number(body.plazas ?? 0);
    const limit = scenario.variant === 'frontera' ? 2 : 3;
    const accepted = Number.isInteger(n) && n >= 1 && n <= Math.min(limit, scenario.stock);

    if (accepted) {
      scenario.stock -= n;
    } else if (scenario.variant === 'efecto') {
      scenario.stock -= 1;
    }
    scenario.processed = true;

    return sendJson(res, accepted ? 201 : 409, {
      resultado: accepted ? 'aceptada' : 'rechazada',
    });
  }

  return null;
}

const server = http.createServer(async (req, res) => {
  const reqUrl = new URL(req.url ?? '/', `http://127.0.0.1:${PORT}`);

  res.on('finish', () => {
    if (reqUrl.pathname !== '/health') {
      console.log(`[asvp-fixture] ${req.method} ${reqUrl.pathname} -> ${res.statusCode}`);
    }
  });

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

  let body = {};
  if (req.method === 'POST' || req.method === 'PUT' || req.method === 'PATCH') {
    try {
      body = await readJsonBody(req);
    } catch {
      return sendJson(res, 400, { error: 'invalid_json' });
    }
  }

  const couponHandled = handleCouponRoutes(req, res, reqUrl.pathname, body);
  if (couponHandled !== null) {
    return;
  }

  const reservationHandled = handleReservationRoutes(req, res, reqUrl.pathname, body);
  if (reservationHandled !== null) {
    return;
  }

  return sendJson(res, 404, { error: 'not_found' });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(
    `[asvp-fixture] listening on 0.0.0.0:${PORT} (version ${fixtureConfig.fixture_version})`,
  );
});
