# PrintProfit

[![CI](https://github.com/mrofail/printprofits/actions/workflows/ci.yml/badge.svg)](https://github.com/mrofail/printprofits/actions/workflows/ci.yml)

A Flutter Android app that works out what a 3D print costs to make and what to charge for it. Paste a MakerWorld link and it fills in print time, filament types and weights.

**Stack:** Flutter, Riverpod, Hive, Node.js serverless functions on Vercel

## What it does

- Costs filament (including multi-colour purge waste), electricity, labour, packaging and failed prints
- Solves for the selling price that hits a target margin after Etsy, eBay or other platform fees
- Tracks filament spools and printer profiles
- Keeps a searchable history and exports a shareable price card
- Stores data on the device; only link lookup needs a connection

## How it fits together

```
Flutter app ──POST { url }──> Vercel function ──> MakerWorld / Thingiverse
     │                              │
     └─ Hive (on-device data)       └─ returns one small, normalized JSON shape
```

The app never parses third-party responses itself. If a source changes its format, the fix is a server deploy, not an app release.

## Engineering notes

- **Missing data stays missing.** The MakerWorld function returns `null`, never `0`, for values it can't find, so the app asks for them instead of pricing on bad data.
- **Profile selection.** A model can have many print profiles. The API uses the declared default, then the most downloaded, then the highest rated.
- **Price formula.** Fees are a percentage of the selling price, so price is solved for directly:

  ```
  price = (cost + shipping + fixed fees) / (1 − margin − percentage fees)
  ```

- **Upstream limits.** MakerWorld's endpoint is undocumented and can change. Failures return a clear error and manual entry still works.

## API

`POST /api/makerworld-fetch`

```bash
curl -X POST https://printprofit-eta.vercel.app/api/makerworld-fetch \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://makerworld.com/en/models/2810583"}'
```

Returns `modelName`, `thumbnailUrl`, `filaments[]`, `printTimeMinutes`, `totalWeightGrams`, `colorCount`, `supportRequired` and `profileName`.

| Status | Meaning |
|---|---|
| 400 | `url` missing or not a string |
| 405 | Not a POST |
| 422 | Not a model link, or the source site failed |

`POST /api/thingiverse-fetch` takes the same body and returns name, thumbnail and designer only.

## Run it

Needs Flutter 3.x, the Android SDK and Node.js 22.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

To use your own backend, run `vercel deploy --prod` and set `_kApiBase` in `lib/services/makerworld_service.dart`.

## Test

```bash
node --test test/api/*.test.js   # API, no network needed
flutter test                     # pricing and UI
```

## Layout

```
api/            Vercel functions
lib/models/     Hive data models
lib/providers/  Riverpod state
lib/services/   Pricing, API client, share card, spool tracking
lib/screens/    UI by feature
test/           Flutter tests; test/api/ for the Node functions
```
