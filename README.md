# FlatLens

**Offline-first apartment visit inspector for big cities** — built with **Flutter** for Android & iOS with zero paid services, zero accounts, and zero trackers.

<p>
  <img src="docs/screens/lista.png" width="24%" alt="Visits">
  <img src="docs/screens/ficha.png" width="24%" alt="Flat summary, blueprint theme">
  <img src="docs/screens/visor.png" width="24%" alt="Solar visor">
  <img src="docs/screens/comparar.png" width="24%" alt="Comparator">
</p>

## Why FlatLens?
Most urban housing tools are either basic checklists, locked behind subscriptions (e.g. solar trackers), full of ads (e.g. sound meters), or rely on cloud accounts. FlatLens combines four practical visit instruments into a clean, architectural offline app:

- **Solar Visor** — Direct sun through every window of the flat in summer, today and winter, in **local clock time** (daylight saving included). Astronomical formulas for both hemispheres, compass or manual dial, GPS or offline city presets, and three levels of outside obstruction.
- **Silence Meter** — 10-second readings with the window closed and open, by time of day. Averages are energy averages (Leq), as decibels require. *(For comparing your own visits; not a calibrated sound meter.)*
- **Guided visit** — Seven steps in the order you walk through a flat: street, condition, sun, noise, photos, questions for the landlord and first impression.
- **Appointments** — Date, time and a local reminder; flats can be to visit, visited, applied for or ruled out.
- **Real cost** — Rent, fees and utilities per month, cash to move in and first-year cost against your budget.
- **Editable checklist, pros and cons, landlord questions.**
- **Comparator** — Up to 3 flats across **Light, Silence, Cost, Condition and Location**, with your own priorities. Areas nobody measured do not count, and flats with too little data are marked as provisional.
- **Tagged photos and PDF** — Inspection report and a deposit handover record with timestamps.
- **Sharing and backup** — One flat as `.flatlens`, everything as `.flatlensbackup`. Both open straight from a chat or file app.

## Supported Languages (6)
- English (`en`)
- Español (`es`)
- Français (`fr`)
- Deutsch (`de`) — including *Kaltmiete / Nebenkosten / Warmmiete* terminology
- Italiano (`it`)
- Português (`pt`)

Units (`m²` / `sq ft`) and currencies (`€`, `$`, `£`, `CHF`) are configurable independently.

## Privacy
- **100% offline** (SQLite + local app storage + SharedPreferences), and excluded from Android cloud backup
- **No accounts, no backend, no analytics, no ads**
- Progressive permissions: camera, microphone, GPS and notifications are requested only when opening the matching instrument.

## Signing
Releases need your own key to be able to update an installed copy: [docs/FIRMA.md](docs/FIRMA.md) (Spanish).

## Project Structure
```text
lib/
├── core/         # SolarEngine, SolarClock, ScoringEngine, acoustics, l10n helpers
├── data/         # SQLite VisitRepository, SettingsRepository, sample flats
├── l10n/         # 6-language ARB files + generated AppLocalizations
├── models/       # FlatVisit, VisitPhoto, AppSettings, ScoreWeights
├── screens/      # Visits, Visit, Guided Visit, Solar Visor, Noise, Photos, Compare, Checklist, Settings
├── services/     # Compass, noise, reminders, PDF, .flatlens files, incoming files
├── state/        # AppController (ChangeNotifier)
├── theme/        # Tracing paper (light) and blueprint (dark)
└── widgets/      # SunStrip, VisitCover, SolarDial, ScoreRing, RadarChart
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
