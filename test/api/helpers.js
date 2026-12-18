const https = require('node:https');
const { EventEmitter } = require('node:events');

// Replaces https.get so tests never touch the network. Returns the URLs called.
function stubHttps(t, { status = 200, body = {}, error } = {}) {
  const calls = [];
  t.mock.method(https, 'get', (url, _options, onResponse) => {
    calls.push(url);
    const req = new EventEmitter();
    req.setTimeout = () => {};
    req.destroy = () => {};
    process.nextTick(() => {
      if (error) { req.emit('error', error); return; }
      const res = new EventEmitter();
      res.statusCode = status;
      onResponse(res);
      res.emit('data', typeof body === 'string' ? body : JSON.stringify(body));
      res.emit('end');
    });
    return req;
  });
  return calls;
}

async function call(handler, { method = 'POST', body } = {}) {
  const out = { status: 200, body: undefined, headers: {} };
  const res = {
    setHeader: (k, v) => { out.headers[k] = v; },
    status: (code) => { out.status = code; return res; },
    json: (value) => { out.body = value; },
    end: () => {},
  };
  await handler({ method, body }, res);
  return out;
}

module.exports = { stubHttps, call };
