import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { app } from '../app.js';

let server: ReturnType<typeof app.listen>;
let baseUrl: string;

before(async () => {
  server = app.listen(0, '127.0.0.1');
  await new Promise<void>((resolve) => server.once('listening', resolve));
  const address = server.address();
  if (!address || typeof address === 'string') throw new Error('Test server did not bind a TCP port.');
  baseUrl = `http://127.0.0.1:${address.port}`;
});

after(async () => {
  await new Promise<void>((resolve, reject) =>
    server.close((error) => (error ? reject(error) : resolve())),
  );
});

test('health endpoint is live without an Atlas URI and exposes no credentials', async () => {
  const response = await fetch(`${baseUrl}/health`);
  const body = (await response.json()) as Record<string, unknown>;
  assert.equal(response.status, 200);
  assert.equal(body.status, 'ok');
  assert.equal(body.database, 'not_configured');
  assert.equal(JSON.stringify(body).includes('mongodb+srv://'), false);
});

test('commodity catalog supports Vietnamese search', async () => {
  const response = await fetch(`${baseUrl}/api/v1/commodities?q=${encodeURIComponent('cà phê')}`);
  const body = (await response.json()) as { items: Array<{ id: string }> };
  assert.equal(response.status, 200);
  assert.deepEqual(body.items.map((item) => item.id), ['coffee-robusta', 'coffee-arabica']);
});

test('latest prices return unavailable instead of fabricated values without MongoDB', async () => {
  const response = await fetch(`${baseUrl}/api/v1/market/prices/latest`);
  const body = (await response.json()) as { code: string; items: unknown[] };
  assert.equal(response.status, 503);
  assert.equal(body.code, 'PRICE_SOURCE_UNAVAILABLE');
  assert.deepEqual(body.items, []);
});
