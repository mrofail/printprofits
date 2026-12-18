const https = require('https');

function extractThingId(url) {
  const match = url.match(/thingiverse\.com\/thing:(\d+)/);
  return match ? match[1] : null;
}

async function fetchJson(url, headers) {
  return new Promise((resolve, reject) => {
    const req = https.get(url, { headers }, (res) => {
      let body = '';
      res.on('data', (chunk) => { body += chunk; });
      res.on('end', () => {
        if (res.statusCode < 200 || res.statusCode >= 300) {
          reject(new Error(`Thingiverse returned HTTP ${res.statusCode}`));
          return;
        }
        try { resolve(JSON.parse(body)); }
        catch (e) { reject(new Error('Invalid JSON from Thingiverse')); }
      });
    });
    req.on('error', reject);
    req.setTimeout(8000, () => { req.destroy(); reject(new Error('Request timed out')); });
  });
}

module.exports = async (req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') { res.status(200).end(); return; }
  if (req.method !== 'POST') { res.status(405).json({ error: 'Method not allowed' }); return; }

  const { url } = req.body || {};
  if (!url || typeof url !== 'string') { res.status(400).json({ error: 'url is required' }); return; }

  const thingId = extractThingId(url);
  if (!thingId) { res.status(422).json({ error: 'Could not extract thing ID from URL. Expected format: https://www.thingiverse.com/thing:XXXXXX' }); return; }

  // Thingiverse public API — returns name and thumbnail only (no filament/time data)
  const apiUrl = `https://api.thingiverse.com/things/${thingId}`;
  try {
    const data = await fetchJson(apiUrl, {
      'User-Agent': 'Mozilla/5.0 (compatible; PrintProfit/1.0)',
      'Accept': 'application/json',
    });
    res.json({
      modelName: data.name || `Thing ${thingId}`,
      thumbnailUrl: data.thumbnail || '',
      designer: (data.creator && data.creator.name) || '',
      manualEntryRequired: true,
    });
  } catch (e) {
    res.status(422).json({ error: `Fetch failed: ${e.message}` });
  }
};
