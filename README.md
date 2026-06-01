# PrintProfit — 3D Print Cost Calculator

Know your costs. Price with confidence.

PrintProfit is a Flutter Android app for 3D printing hobbyist sellers. Calculate the exact cost of every print — filament, electricity, labor, platform fees — and arrive at a data-driven selling price for Etsy, eBay, Facebook Marketplace, or local sales.

## Features

- **Accurate cost breakdown**: filament (multi-color/AMS support), electricity, failure buffer, labor, post-processing, packaging
- **Smart pricing**: algebraic formula solving for your desired profit margin after platform fees
- **MakerWorld & Thingiverse integration**: paste a URL to auto-fill model name, print time, and filament data
- **Shareable results card**: export a premium PNG card to share in 3D printing communities
- **Full offline support**: all data stored locally with Hive — no account required
- **Inventory management**: track filament spools (auto-decrement on save), manage printer profiles
- **History**: search and filter past calculations

## Setup

### Prerequisites

- Flutter SDK 3.x (https://flutter.dev/docs/get-started/install)
- Android SDK with API level 21+ target
- Node.js 18+ (for Vercel backend)
- Vercel CLI (`npm i -g vercel`)

### Flutter App

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate Hive type adapters (required before building)
dart run build_runner build --delete-conflicting-outputs

# 3. Run on connected Android device or emulator
flutter run

# 4. Build release APK
flutter build apk --release
```

### Vercel Backend (MakerWorld / Thingiverse fetch)

```bash
# Deploy to Vercel
vercel deploy --prod
```

After deploying, update the API base URL in `lib/services/makerworld_service.dart`:

```dart
const String _kApiBase = 'https://YOUR_APP.vercel.app';
```

## Project Structure

```
lib/
  main.dart               — Entry point: Hive init → ProviderScope → app
  app.dart                — MaterialApp, theme, routing, MainShell (IndexedStack)
  theme/                  — AppColors, AppTextStyles, AppTheme (dark + light)
  models/                 — Hive-annotated data models (6 classes)
  providers/              — Riverpod StateNotifier providers
  services/               — Calculator logic, API calls, share card, spool tracker
  widgets/                — 10 reusable widgets
  screens/                — All screens organized by feature
  utils/                  — Currency formatter, validators, URL parser, Hive init
api/
  makerworld-fetch.js     — Vercel function: scrape MakerWorld model data
  thingiverse-fetch.js    — Vercel function: scrape Thingiverse model name
  health.js               — Health check endpoint
```

## Pricing Formula

```
suggestedPrice = (totalCost + shippingCost + fixedFees)
                 / (1 − desiredMargin% − Σ(platformFee%))
```

All costs including filament, purge waste (AMS), electricity, labor, failure buffer, packaging, and post-processing are summed before applying the algebraic pricing solve.

---

## Google Play Store Listing

**Title:** PrintProfit - 3D Print Pricing

**Short description:**
Calculate filament cost, electricity, and profit margin for every 3D print.
Paste a MakerWorld link to auto-fill print data instantly.

**Full description:**
PrintProfit is the essential pricing tool for 3D printing sellers. Whether you sell on Etsy, Facebook Marketplace, eBay, or locally, PrintProfit calculates your true cost per print and suggests the right selling price to hit your profit target.

**Key features:**
• Exact filament cost tracking with spool inventory management
• AMS purge waste calculation for multi-color Bambu Lab prints
• Electricity cost based on printer wattage and print time
• Labor, post-processing, packaging, and failure rate included
• Platform fee support: Etsy, eBay, Facebook, custom
• Auto-fill from MakerWorld URL (model name, filament data, print time)
• Shareable pricing card — export as PNG to share in 3D printing communities
• Printer profiles for Bambu A1/P1S/X1C, Prusa MK4/XL, Ender 3, Voron, and more
• Fully offline — no account or internet required for calculations

**Keywords to target:**
3d print cost calculator, filament cost calculator, bambu lab tools,
3d printing profit, etsy 3d print pricing, makerworld, print cost estimator,
ender 3 calculator, prusa cost, 3d printing business, how much to charge 3d prints,
bambu lab, bambu a1 mini, bambu p1s, bambu x1c, creality ender, prusa mk4,
voron printer, fdm printing cost, resin printing cost, 3d print seller
