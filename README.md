# ArcGlass Docs

A multi-format mobile document viewer, editor, and offline converter built with **Flutter** for **Android (API 34+, Poco F5 120Hz optimized)** and **iOS (ProMotion 120Hz)**.

## Key Features

### 1. Zero-Gravity Liquid Glass Physics & Rendering
- **Mass-Spring-Damper Engine**: Apple-style spring simulation with damping ratio `ζ = 0.85` and natural frequency `ω = 28 rad/s` (`k = 784`, `c = 47.6`) in [`liquid_physics.dart`](lib/physics/liquid_physics.dart).
- **Real-Time Frosted Satin Shader**: `BackdropFilter` Gaussian blur (`radius: 35dp`), cyan/custom ambient refraction, `1dp` perimeter highlight rim, faint internal glow, and continuous squircle curvature (`32–40dp`).
- **Zero-Gravity Tilt Parallax**: Accelerometer-coupled z-axis micro-shadow and tilt shift via `sensors_plus`.
- **Elastic Water-Tension Ripples**: Expanding ripple wave on tap across frosted glass surfaces.

### 2. Multi-Format Offline Document Engine
- **Supported Formats**: `PDF`, `DOC/DOCX`, `PPT/PPTX`, `TXT/MD`, `PNG/JPEG` via [`document_engine.dart`](lib/engine/document_engine.dart).
- **Offline Conversion Matrix**: `PDF ⇄ DOCX ⇄ PPTX ⇄ TXT ⇄ MD ⇄ PNG/JPEG` (uses pure-Dart `pdf`, `archive`, `xml`, and `image` packages — zero cloud uploads).
- **Target Size Compressor**: Adaptive DPI scaling, asset quality slider, and font subsetting toggle with live savings preview.
- **OCR / Scan Aperture**: On-device searchable text layer extraction flow.
- **Security & Signing**: Handwritten e-signature canvas, AES-256-CBC password encryption, confidential diagonal watermarking, and redaction support.

### 3. Screen States & Pop-Culture Micro-Motifs
- **Standalone App Drawer Hub**: Opens as a document editor where users can select any file/image format, search/filter recent documents, or start a new blank canvas with **Loki Create / Draw**.
- **State 1 — Full-Screen Minimal Reader**: Floating top pill (`←`, filename + page/size, pulsing **Arc Reactor**), slim 1-line bottom capsule with only `[ Mobile View ] [ Preview ] [ Edit ]`. Single-tap anywhere dismisses all bars into 100% borderless mode.
- **State 2 — Jarvis Editor Mode**: Spring-expanded 2×4 Liquid Glass dashboard + formatting sub-dock (`12pt`, font, color, undo/redo, `Jarvis AI Assist ✦`):
  1. **Edit Text** — Iron Man Stark (amber-gold/crimson, micro Arc Reactor)
  2. **Add Text** — Steel/Cyan (`T+` tech badge)
  3. **Highlight** — Spider-Man (crimson web motif, Spider badge)
  4. **Draw / Create** — **Loki** (royal emerald & antique gold, horned-helm micro-badge, freehand ink & new blank canvas pages)
  5. **Transform** — Ben 10 Omnitrix (`#00FF66` emerald, circular Omnitrix badge)
  6. **Compress** — Thor Mjolnir (slate/lightning-blue, hammer badge)
  7. **OCR / Scan** — Pokémon (crimson/white scan aperture, Pokéball badge)
  8. **Sign & Seal** — Doctor Doom (emerald-steel armor crest, e-signature & AES-256 vault)

## Build & Run

```bash
flutter pub get
flutter analyze
flutter test

# Android (API 34+, 120Hz tuned)
flutter build apk --release

# iOS (ProMotion 120Hz enabled in Info.plist)
flutter build ios --release
```
