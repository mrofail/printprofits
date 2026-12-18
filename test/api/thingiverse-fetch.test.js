const test = require('node:test');
const assert = require('node:assert/strict');
const handler = require('../../api/thingiverse-fetch');
const { stubHttps, call } = require('./helpers');

const URL = 'https://www.thingiverse.com/thing:123';

test('returns name and designer', async (t) => {
  stubHttps(t, { body: { name: 'Bracket', creator: { name: 'sam' } } });
  const { status, body } = await call(handler, { body: { url: URL } });
  assert.equal(status, 200);
  assert.equal(body.modelName, 'Bracket');
  assert.equal(body.designer, 'sam');
  assert.equal(body.manualEntryRequired, true);
});

test('an upstream error is not reported as a successful lookup', async (t) => {
  stubHttps(t, { status: 401, body: { error: 'Unauthorized' } });
  const { status, body } = await call(handler, { body: { url: URL } });
  assert.equal(status, 422);
  assert.match(body.error, /HTTP 401/);
});

test('rejects bad requests without calling upstream', async (t) => {
  const calls = stubHttps(t);
  assert.equal((await call(handler, { body: { url: 42 } })).status, 400);
  assert.equal((await call(handler, { body: { url: 'https://example.com' } })).status, 422);
  assert.equal(calls.length, 0);
});
