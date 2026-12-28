# FlatLens

**Offline-first apartment visit inspector for big cities** — built with **Flutter** for Android & iOS with zero paid services, zero accounts, and zero trackers.

## Why FlatLens?
Most urban housing tools are either basic checklists, locked behind subscriptions (e.g. solar trackers), full of ads (e.g. sound meters), or rely on cloud accounts. FlatLens combines four practical visit instruments into a clean, architectural offline app:

- **Solar Visor** — Dual-solstice (Summer / Winter) direct sunlight calculator using pure astronomical formulas supporting **Northern & Southern hemispheres**, live tilt-compensated compass with indoor magnetic interference detection, manual drag dial, GPS or offline city presets, and view obstruction presets (`Open`, `Street`, `Courtyard`).
- **Silence Meter** — 10-second live decibel capture with real-time waveform visualizer for **Window Closed vs. Window Open**, calculating window insulation delta (`dB`), plus mic calibration offset and manual fallback slider. *(Relative visit-to-visit comparison only; not a calibrated legal sound meter.)*
- **Tagged Photos & Deposit Handover PDF** — Quick-capture gallery with 1-tap category pills (`Living`, `Kitchen`, `Bath`, `Bedroom`, `Defect`, `Meter`, `View`), automatic compression, notes, and timestamps. Export a dedicated **Deposit Handover PDF** containing only defect and meter evidence.
- **Real Cost & Tactile Checklist** — Separates advertised rent, HOA/building fees (`Nebenkosten` / `Charges`), utilities, deposit, and agency fees into **Real Monthly Cost**, **Price per m² / sq ft**, and **Cash to Move In**.
- **5-Axis Radar Comparator** — Compare up to 3 shortlisted flats simultaneously across **Light · Silence · Cost · Condition · Location**, with live priority sliders that re-rank options immediately.
- **Zero-Server Sharing (`.flatlens`)** — Pack any visit and its photos into a `.flatlens` ZIP archive to share via WhatsApp/AirDrop/Drive, and import it straight into a partner's or roommate's app.

## Supported Languages (6)
- English (`en`)
- Español (`es`)
- Français (`fr`)
- Deutsch (`de`) — including *Kaltmiete / Nebenkosten / Warmmiete* terminology
- Italiano (`it`)
- Português (`pt`)

Units (`m²` / `sq ft`) and currencies (`€`, `$`, `£`, `CHF`) are configurable independently.

## Privacy
- **100% offline** (SQLite + local app storage + SharedPreferences)
- **No accounts, no backend, no analytics, no ads**
- Progressive permissions: camera, microphone, and GPS are requested only when opening the matching instrument.

## Project Structure
```text
lib/
├── core/         # Pure-Dart SolarEngine, ScoringEngine, l10n helpers
├── data/         # SQLite VisitRepository, SettingsRepository, sample flats
├── l10n/         # 6-language ARB files + generated AppLocalizations
├── models/       # FlatVisit, VisitPhoto, AppSettings, ScoreWeights
├── screens/      # Visits, Visit Cockpit, Solar Visor, Noise Meter, Photos, Compare, Settings
├── services/     # CompassService, NoiseSampler, PdfExportService, PackageTransferService
├── state/        # AppController (ChangeNotifier)
├── theme/        # Paper Light & Carbon Dark architectural theme
└── widgets/      # ScoreRing, SolarDial, NoiseWaveVisualizer, RadarChart
```

## Build & Verify
```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
# On macOS for iOS:
# flutter build ios
```
