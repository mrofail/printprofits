const https = require('https');

function extractModelId(url) {
  const match = url.match(/makerworld\.com\/(?:[a-z]{2}\/)?models\/(\d+)/);
  return match ? match[1] : null;
}

// Returns a finite number or null — never 0 as a "missing" sentinel.
function toNum(v) {
  if (v === null || v === undefined || v === '') return null;
  const n = typeof v === 'number' ? v : Number(v);
  return Number.isFinite(n) ? n : null;
}

function fetchJson(url, headers) {
  return new Promise((resolve, reject) => {
    const req = https.get(url, { headers }, (res) => {
      let body = '';
      res.on('data', (chunk) => { body += chunk; });
      res.on('end', () => {
        if (res.statusCode < 200 || res.statusCode >= 300) {
          reject(new Error(`MakerWorld returned HTTP ${res.statusCode}`));
          return;
        }
        try { resolve(JSON.parse(body)); }
        catch (e) { reject(new Error('Invalid JSON response from MakerWorld')); }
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

  const modelId = extractModelId(url);
  if (!modelId) { res.status(422).json({ error: 'Could not extract model ID from URL. Expected format: https://makerworld.com/en/models/XXXXXX' }); return; }

  try {
    // The legacy /api/v1/design/detail endpoint is dead (404). Real model data
    // lives at design-service/design/{id}; per-print-profile filament weights
    // and print time are nested under instances[].instanceFilaments / .prediction.
    const apiUrl = `https://makerworld.com/api/v1/design-service/design/${modelId}`;
    const data = await fetchJson(apiUrl, {
      'Accept': 'application/json',
      'Referer': `https://makerworld.com/en/models/${modelId}`,
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    });

    // Each instance is one selectable print profile. Choose, in order:
    //   1. the design's declared default (defaultInstanceId — the isDefault flag
    //      is unreliable; it can be false even for the default profile),
    //   2. the most-downloaded profile,
    //   3. the highest-rated (score × ratingCount),
    //   4. the first.
    const instances = Array.isArray(data.instances) ? data.instances : [];
    let instance =
      instances.find((i) => i && i.id === data.defaultInstanceId) || null;
    if (!instance && instances.length > 0) {
      instance = [...instances].sort((a, b) => {
        const dl = (toNum(b.downloadCount) || 0) - (toNum(a.downloadCount) || 0);
        if (dl !== 0) return dl;
        const ra = (toNum(a.score) || 0) * (toNum(a.ratingCount) || 0);
        const rb = (toNum(b.score) || 0) * (toNum(b.ratingCount) || 0);
        return rb - ra;
      })[0];
    }
    instance = instance || {};

    const filaments = (Array.isArray(instance.instanceFilaments) ? instance.instanceFilaments : [])
      .map((f) => ({
        material: f.type || null,
        colorName: f.color || null,
        colorHex: f.color || null,
        weightGrams: toNum(f.usedG),       // usedG arrives as a string
        lengthMeters: toNum(f.usedM),
      }));

    const printTimeSeconds = toNum(instance.prediction);
    const printTimeMinutes = printTimeSeconds === null ? null : Math.round(printTimeSeconds / 60);

    // Total weight: prefer the instance figure, else sum the per-color weights.
    let totalWeightGrams = toNum(instance.weight);
    if (totalWeightGrams === null) {
      const sum = filaments.reduce((s, f) => s + (f.weightGrams || 0), 0);
      totalWeightGrams = sum > 0 ? sum : null;
    }

    const colorCount = toNum(instance.materialColorCnt)
      ?? (filaments.length > 0 ? filaments.length : null);

    res.json({
      modelName: data.title || null,
      thumbnailUrl: instance.cover || data.coverUrl || null,
      filaments,
      printTimeMinutes,
      totalWeightGrams,
      colorCount,
      supportRequired: instance.needAms === true,
      profileName: instance.title || null,
    });
  } catch (e) {
    res.status(422).json({ error: `Fetch failed: ${e.message}` });
  }
};
