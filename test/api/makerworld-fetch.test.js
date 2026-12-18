const test = require('node:test');
const assert = require('node:assert/strict');
const handler = require('../../api/makerworld-fetch');
const design = require('./fixtures/makerworld-design.json');
const { stubHttps, call } = require('./helpers');

const URL = 'https://makerworld.com/en/models/1001';

test('returns the default profile, with numbers parsed from strings', async (t) => {
  stubHttps(t, { body: design });
  const { status, body } = await call(handler, { body: { url: URL } });
  assert.equal(status, 200);
  assert.equal(body.profileName, 'Default profile');
  assert.equal(body.printTimeMinutes, 547);
  assert.equal(body.totalWeightGrams, 200);
  assert.equal(body.colorCount, 2);
  assert.deepEqual(body.filaments.map((f) => f.weightGrams), [150, 50]);
});

test('falls back to the most-downloaded profile', async (t) => {
  stubHttps(t, { body: { ...design, defaultInstanceId: 999 } });
  const { body } = await call(handler, { body: { url: URL } });
  assert.equal(body.profileName, 'Popular profile');
});

test('missing data is null, never zero', async (t) => {
  stubHttps(t, { body: { title: 'Bare model' } });
  const { body } = await call(handler, { body: { url: URL } });
  assert.equal(body.printTimeMinutes, null);
  assert.equal(body.totalWeightGrams, null);
  assert.deepEqual(body.filaments, []);
});

test('accepts every share URL format', async (t) => {
  const calls = stubHttps(t, { body: design });
  for (const url of [
    'https://makerworld.com/models/1001',
    'https://makerworld.com/models/1001?appSharePlatform=copy',
    'https://makerworld.com/en/models/1001#profileId-2',
  ]) {
    assert.equal((await call(handler, { body: { url } })).status, 200, url);
  }
  assert.deepEqual([...new Set(calls)], [
    'https://makerworld.com/api/v1/design-service/design/1001',
  ]);
});

test('rejects bad requests without calling upstream', async (t) => {
  const calls = stubHttps(t);
  assert.equal((await call(handler, { method: 'GET' })).status, 405);
  assert.equal((await call(handler, {})).status, 400);
  assert.equal((await call(handler, { body: { url: 42 } })).status, 400);
  assert.equal((await call(handler, { body: { url: 'https://example.com' } })).status, 422);
  assert.equal(calls.length, 0);
});

test('reports upstream failures', async (t) => {
  stubHttps(t, { status: 503 });
  const { status, body } = await call(handler, { body: { url: URL } });
  assert.equal(status, 422);
  assert.match(body.error, /HTTP 503/);
});

test('reports invalid JSON', async (t) => {
  stubHttps(t, { body: '<html>' });
  const { status, body } = await call(handler, { body: { url: URL } });
  assert.equal(status, 422);
  assert.match(body.error, /Invalid JSON/);
});
