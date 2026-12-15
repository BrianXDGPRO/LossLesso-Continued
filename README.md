# LossLesso-Continued

<p align="center">
  <strong>Continuation of LossLesso — Audiophile Offline &amp; Navidrome Audio Fidelity Analyzer for Android</strong>
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.50%2B-02569B?logo=flutter&logoColor=white" />
  <img alt="Android" src="https://img.shields.io/badge/Android-API%2026%2B-3DDC84?logo=android&logoColor=white" />
  <img alt="HD Spectrogram" src="https://img.shields.io/badge/Spectrogram-HD%201600x1024-8A2BE2" />
  <img alt="OpenSubsonic" src="https://img.shields.io/badge/Navidrome-Subsonic%20v1.16.1-00C2A8" />
  <img alt="Languages" src="https://img.shields.io/badge/i18n-English%20%7C%20Espa%C3%B1ol-blue" />
</p>

**LossLesso-Continued** is the active continuation repository of [`LuisNafate/LossLesso`](https://github.com/LuisNafate/LossLesso). The Android application remains **LossLesso**, expanded with a high-definition **`1600x1024` FFT spectrogram engine**, **16x lossless vector zoom + on-demand Re-FFT**, **full Navidrome / OpenSubsonic streaming & untouched file audit**, a **Local folder explorer**, a **persistent background audio player**, and **itemized score explanations**. While the spectrogram's visual layout and classic color palette are **visually inspired by Spek** for audiophile familiarity, the entire FFT engine, windowing, and rendering pipeline are built independently from scratch in Dart (no Spek engine or source code is used).

---

## Key Features

- **HD Spectrogram Engine (`1600 x 1024`)**
  - Native in-isolate **Radix-2 Cooley-Tukey FFT** written from scratch in Dart supporting `Hann` and `Blackman-Harris` windows, coherent-gain dBFS normalization, and multi-frame linear power averaging.
  - Preserves true sample rates up to **Hi-Res (88.2 / 96 / 192 kHz)** via FFmpegKit (`pcm_s24le`) and native Android `MediaCodec` fallback (`44.1 / 48 / 96 kHz` Nyquist accuracy).
  - Visual style inspired by classic desktop analyzers like Spek (SoX-style default palette) alongside Thermal, Violet, and Emerald themes, configurable dynamic range (`-120 dB` real floor, `-100 dB`, `-90 dB` contrast), toggleable cutoff line, and linear/logarithmic frequency scales — using our own independent DSP and rendering engine rather than Spek's codebase.
  - Automated authenticity diagnosis (**Authentic / Possible Fake / Inconclusive**) detecting lossy MP3/AAC brickwall cutoffs (16 kHz / 18-20 kHz) vs true lossless/Hi-Res extension.
- **16x Lossless Vector Zoom & On-Demand Re-FFT**
  - Axes, ticks, dB color bar, stream header, cutoff indicator, and Hz/dB crosshair remain razor-sharp at any magnification.
  - Deep zoom automatically triggers a **4096-pt HD Re-FFT** strictly inside the visible time/frequency viewport.
  - Export clean **2400 x 1200 HD PNGs** for sharing or offline archiving.
- **Fidelity Score Breakdown**
  - Explains exactly why each track received its score out of 100 (`Format /35`, `Bitrate /30`, `Sample Rate /20`, `Bit Depth /15`) with per-metric rationale and direct link to visual spectrogram confirmation.
- **Navidrome / OpenSubsonic Integration**
  - Salted MD5 token authentication (`v1.16.1`) supporting HTTP and HTTPS self-hosted servers.
  - Browse recent albums, full album grid, artists, playlists, and live catalog search.
  - Stream in untouched **RAW** quality (`stream.view?format=raw`) or download original masters (`download.view`) with live progress percentage and instant jump to HD Spectrogram inspection.
- **Local Music Explorer**
  - Optionally link any device music folder (or quick-pick `Music` / `Download`) to browse **Albums**, **Recent**, **Artists**, and **Folders** without duplicating files on disk.
  - Play tracks directly, audit their HD Spectrogram in one tap, or bookmark favorites into your Library.
- **Persistent Background Player & Synced Playhead**
  - Unobtrusive floating **Mini Player** across all tabs and detail views (`Play/Pause`, progress bar, seek, stop).
  - Optional translucent **synced playback line** tracking live playback position smoothly across the spectrogram.
- **Responsive Tablet & Phone UI + Bilingual EN/ES**
  - Adaptive multi-column album grids, fullscreen landscape studio inspector, 4 visual themes (Dark, Light, Banana, OLED), customizable skip intervals (`5s/10s/15s/30s`), and automatic or manual English/Spanish localization.

---

## Installation

### Option 1: Obtainium (Automatic GitHub Releases Updates)
1. Install [Obtainium](https://obtainium.imranr.dev/) on Android.
2. Tap this one-click link on your device: [**Add LossLesso to Obtainium**](https://apps.obtainium.imranr.dev/redirect?r=obtainium://add/%7B%22id%22%3A%22com.losslesso.app.losslesso%22%2C%22url%22%3A%22https%3A%2F%2Fgithub.com%2FBrianXDGPRO%2FLossLesso-Continued%22%2C%22author%22%3A%22BrianXDGPRO%22%2C%22name%22%3A%22LossLesso%22%7D).
   - Or manually: open Obtainium -> **Add App** -> paste `https://github.com/BrianXDGPRO/LossLesso-Continued` and pick the APK matching your device (`arm64-v8a` for modern 64-bit devices).

### Option 2: Self-Hosted F-Droid / Neo Store Repository
Add this repository in **F-Droid** (`Settings -> Repositories -> +`) or **Neo Store**, or scan the QR code below:

- **Repository URL**: `https://brianxdgpro.github.io/LossLesso-Continued/fdroid/repo`
- **SHA-256 Fingerprint**: `99D3D549A3BA30393B9BC7435A6E0969840347D7F5F9638C72CB921A3AEECA7F`

<p>
  <img src="screenshots/fdroid_repo_qr.png" alt="F-Droid Repository QR Code" width="220" />
</p>

### Option 3: Direct APK Download
Download the signed release APKs directly from [**GitHub Releases**](https://github.com/BrianXDGPRO/LossLesso-Continued/releases/latest):
- `app-arm64-v8a-release.apk` (recommended for modern 64-bit phones and tablets)
- `app-armeabi-v7a-release.apk` (32-bit Android devices)
- `app-x86_64-release.apk` (PC emulators / x86_64 devices)

---

## Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <img src="screenshots/spectrogram_hd.png" alt="Fullscreen HD 1600x1024 Spectrogram" /><br />
      <sub><b>Fullscreen Studio Spectrogram (HD 1600x1024, W:2048, F:Hann)</b></sub>
    </td>
    <td align="center" width="50%">
      <img src="screenshots/spectrogram_sync.png" alt="Spectrogram with Verdict, Synced Playhead and Mini Player" /><br />
      <sub><b>Authenticity Diagnosis, Synced Playhead &amp; Persistent Mini Player</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="screenshots/navidrome.png" alt="Navidrome Catalog Grid" /><br />
      <sub><b>Navidrome / OpenSubsonic Responsive Album Grid</b></sub>
    </td>
    <td align="center" width="50%">
      <img src="screenshots/local_music.png" alt="Local Folder Music Explorer" /><br />
      <sub><b>Local Folder Explorer (Direct Play &amp; One-Tap HD Spectrogram)</b></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="screenshots/player.png" alt="Audio Player with Live Navidrome Download Progress" /><br />
      <sub><b>RAW Stream Player &amp; Live Untouched Download Progress</b></sub>
    </td>
    <td align="center" width="50%">
      <img src="screenshots/preferences.png" alt="Themes, Language, Playback and FFT Preferences" /><br />
      <sub><b>Themes, Language, Playback &amp; FFT Engine Preferences</b></sub>
    </td>
  </tr>
</table>

---

## Requirements & Build

- **Flutter**: `3.41+` (tested on Flutter `3.50.3`)
- **Java / Gradle**: Temurin JDK `17` or `21` (Gradle `9.5.0`, AGP `9.3.1`, Android API `36`)
- **Target**: Android 8.0+ (API 26+)

```bash
# Install dependencies & generate localizations
flutter pub get
flutter gen-l10n

# Static analysis & unit/widget tests
flutter analyze
flutter test

# Run on connected Android device or emulator
flutter run

# Build production APKs
flutter build apk --release --split-per-abi
```

Generated split APKs are output to:

```text
build/app/outputs/flutter-apk/
├── app-armeabi-v7a-release.apk
├── app-arm64-v8a-release.apk
└── app-x86_64-release.apk
```

---

## Project Architecture

```text
lib/
├── app/                      # App entry, theme binding, locale & scroll behavior
├── core/
│   ├── db/                   # SQLite schema & v2 migrations
│   ├── di/                   # Riverpod dependency providers
│   ├── file/                 # Cross-platform picker & collision-safe storage helpers
│   ├── preferences/          # Language, auto-play & quick-skip preferences
│   ├── routing/              # GoRouter shell & modal/detail routes
│   ├── theme/                # Dark, Light, Banana & OLED Material 3 themes
│   └── ui/                   # Shared AppScaffold with optional MiniPlayerBar
├── features/
│   ├── fidelity_analysis/    # Heuristic fidelity & DSD scoring engine
│   ├── history/              # Saved analysis history screen
│   ├── import_audio/         # Audio tag/header parser & DSF->WAV converter
│   ├── library/              # Local audited library CRUD & detail views
│   ├── local_music/          # External folder scanner, album/artist/folder explorer
│   ├── navidrome/            # OpenSubsonic/Subsonic REST client, stream & download
│   ├── player/               # Global persistent just_audio controller & vinyl player UI
│   ├── settings/             # Theme, language, playback, FFT & credits settings
│   └── spectrogram/          # Radix-2 FFT engine, colormaps, 16x viewer & PNG export
├── l10n/                     # ARB localization dictionaries (EN & ES)
└── shared/widgets/           # MiniPlayerBar, Artwork caches, Studio Zoom Dialog
```

---

## Critical Developer Notes

### 1. Enhanced Enums — NEVER Use `.name`
**Never access `.name`, `.toString()`, or `describeEnum()` on persisted/serialized enums** (`FidelityLabel`, `AuthenticityVerdict`, `AppThemeType`, `AppLanguageMode`, `SpectrogramColormap`, `FftWindowType`). Flutter AOT tree-shaking in Release builds can strip enum names and trigger `NoSuchMethodError`.
- Always serialize with `.key` and deserialize with `.fromKey(string)`.

### 2. ProGuard / R8 Protection Rules
`android/app/proguard-rules.pro` protects native plugins (`audiotags`, `ffmpeg_kit_flutter_new`, `file_picker`, `just_audio`, etc.) from R8 stripping in Release builds.
- **`ffmpeg_kit_flutter_new`** uses the Java namespace **`com.antonkarpenko.ffmpegkit`** (NOT `com.arthenica.ffmpegkit`). Do not remove these `-keep` rules or `ffmpeg` decoding and `audiotags` metadata reading will fail silently in Release APKs.

### 3. `MainActivity.kt` — Explicit Plugin Registration
Because `MainActivity.kt` overrides `configureFlutterEngine` for the `losslesso/decoder` `MediaCodec` platform channel, it **must** retain:
```kotlin
GeneratedPluginRegistrant.registerWith(flutterEngine)
```

### 4. DSF (DSD) Handling
- DSF copies use stream piping (`openRead().pipe(openWrite())`) to prevent OOM on large SACD files.
- Metadata reads only the first 512 bytes using `ByteData.getUint64()`.
- Live DSF playback is unsupported by Android's ExoPlayer audio sink and displays an explanatory warning, while offline spectral conversion via FFmpegKit remains supported.

---

## Credits & Authorship

- **Development & Design**:
  - [Luis Nafate](https://github.com/LuisNafate) — Original creator of [`LuisNafate/LossLesso`](https://github.com/LuisNafate/LossLesso)
  - [BrianXDGPRO](https://github.com/BrianXDGPRO/) — Maintainer of `LossLesso-Continued` (HD FFT spectrogram engine, Navidrome integration, Local Music explorer, background player & UI/UX enhancements)
