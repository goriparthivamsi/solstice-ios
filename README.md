# Solstice (iOS 26 / watchOS / WidgetKit)

**Solstice** is a Swift 6 / SwiftUI circadian focus timer and spatial ambient rhythm starter app designed around a warm amber-to-twilight-indigo **Liquid Glass** visual language.

## Architecture & Included Modules

- **Liquid Glass Design System (`Solstice/DesignSystem/`)**
  - Animated `MeshGradient` shifting across five circadian phases (`Dawn`, `Daylight`, `Golden Hour`, `Twilight`, `Night`).
  - Translucent refractive card modifier (`.liquidGlassCard(...)`) with specular rim borders; ready to adopt Xcode 26 SDK's native `.glassEffect(...)` directly if you want hardware-accelerated lens refraction.
  - Floating pill tab bar (`FloatingPillTabBar`) with spring `matchedGeometryEffect` selection indicator.
- **App Icon (`Solstice/Assets.xcassets/AppIcon.appiconset/AppIcon.png`)**
  - Embedded 1024×1024 opaque PNG (no alpha channel) generated from the 2K Solstice translucent amber/indigo glass ring icon, plus a web-optimized 512×512 JPEG at `docs/assets/app-icon.jpg`.
- **Breathing 3D Orb Shader (`Solstice/Shaders/BreathingOrb.metal`)**
  - Stitchable SwiftUI Metal `colorEffect` shader rendering volumetric internal glow, Fresnel rim light, organic breathing wobble, and a clockwise etched progress ring.
- **Spatial Soundscape Mixer (`Solstice/Audio/SpatialSoundscapeEngine.swift`)**
  - Real-time procedural `AVAudioEngine` + `AVAudioEnvironmentNode` (HRTF-HQ) mixer synthesizing **Soft Rain** (pink noise), **Warm Vinyl** (low-frequency warmth + crackle), and **Alpine Wind** (LFO-modulated resonant breeze) with per-channel volume and azimuth controls (`-90°` to `+90°`). Plays immediately with zero missing audio assets.
- **Rhythm Insights (`Solstice/Views/Rhythm/RhythmInsightsView.swift`)**
  - `Swift Charts` glowing amber-to-coral-to-violet Catmull-Rom spline & area chart with `Day | Week | Month` Liquid Glass switcher, streak & wind-down tiles, and segmented `Peak Windows` bars.
- **Local-First Persistence (`Solstice/Models/FocusSession.swift`)**
  - CloudKit-compatible SwiftData `@Model` (defaults on all non-optional properties, no `@Attribute(.unique)` constraints) with graceful local-only fallback when CloudKit entitlements aren't provisioned in Simulator.
- **WatchConnectivity Companion (`SolsticeWatch/` + `Shared/SyncPayload.swift`)**
  - Shared `Codable` `SyncPayload` bridging start/pause/reset commands and live session snapshots between iOS and watchOS.
- **WidgetKit, Live Activity, StandBy & Dynamic Island (`SolsticeWidget/`)**
  - Home Screen & Lock Screen/StandBy widgets (`systemSmall`, `systemMedium`, `accessoryCircular`, `accessoryRectangular`) plus Lock Screen Live Activity and compact/expanded/minimal Dynamic Island presentations with interactive `LiveActivityIntent` Pause & End controls.
- **Apple Watch Companion & Complications (`SolsticeWatch/`, `SolsticeWatchWidget/`)**
  - Bidirectional `WatchConnectivity` sync with Taptic Engine wrist haptics (`WKInterfaceDevice`) plus Watch Face Complications & Smart Stack widgets (`accessoryCircular`, `accessoryCorner`, `accessoryRectangular`).
- **GitHub Pages Site (`docs/`)**
  - Static Liquid Glass marketing site, Support/FAQ page, and App Store-ready Privacy Policy ready to serve from `main` / `/docs`.

## Project Structure

```text
solstice-ios/
├── project.yml                  # XcodeGen spec (generates .xcodeproj with all 4 targets)
├── Package.swift                # SwiftPM package for shared SyncPayload + unit tests
├── docs/                        # GitHub Pages site (index, support, privacy, styles.css, assets/)
├── Shared/
│   └── SyncPayload.swift
├── Solstice/
│   ├── App/                     # SolsticeApp.swift, Info.plist, Solstice.entitlements
│   ├── Audio/                   # SpatialSoundscapeEngine.swift
│   ├── DesignSystem/            # LiquidGlassTheme.swift, FloatingPillTabBar.swift, Typography.swift
│   ├── Models/                  # CircadianPhase, FocusSession, SoundscapeTrack, FocusActivityAttributes
│   ├── Services/                # FocusTimerStore, LiveActivityController, WatchConnectivityManager
│   ├── Shaders/                 # BreathingOrb.metal
│   ├── Views/                   # RootTabView, Focus/, Soundscape/, Rhythm/, Settings/
│   └── Assets.xcassets/         # AppIcon.appiconset/AppIcon.png (1024x1024)
├── SolsticeWatch/               # Minimal watchOS companion app
├── SolsticeWidget/              # Home widget + Live Activity / Dynamic Island extension
└── Tests/SolsticeCoreTests/     # Swift Testing (@Test) suite
```

## Quick Setup in Xcode (macOS)

1. **Install XcodeGen** (generates the full multi-target `.xcodeproj` automatically):
   ```bash
   brew install xcodegen
   ```
2. **Generate and open the project**:
   ```bash
   cd solstice-ios
   xcodegen generate
   open Solstice.xcodeproj
   ```
3. **Configure Signing & Capabilities**:
   - Select the **Solstice**, **SolsticeWidget**, and **SolsticeWatch** targets -> **Signing & Capabilities**.
   - Pick your Apple Developer Team and replace `com.vamsigoriparthi.solstice` with your registered bundle ID prefix if needed.
   - Update the matching **App Group** (`group.com.vamsigoriparthi.solstice`) and **iCloud Container** (`iCloud.com.vamsigoriparthi.solstice`) in both entitlements files if you change the bundle prefix.
4. **Optional: Adopt native iOS 26 `.glassEffect()`**:
   - On Xcode 26 SDK with iOS 26 deployment target, you can swap `.fill(.ultraThinMaterial)` inside `LiquidGlassCardModifier` for `.glassEffect(.regular.interactive(), in: shape)`.

## Simulator Testing

- **iOS App & Live Activity**: Select the `Solstice` scheme targeting an iPhone 16 Pro / 17 Pro Simulator (iOS 18+ or iOS 26). Tap **Begin Focus** to start the breathing Metal orb, trigger the Dynamic Island countdown, and enable spatial audio.
- **Circadian Theme Preview**: Open **More (Settings)** -> turn off *Auto-shift with local sun schedule* to preview `Dawn`, `Daylight`, `Golden Hour`, `Twilight`, and `Night` palettes immediately.
- **Paired Apple Watch Sync**: Run the `SolsticeWatch` scheme on a paired Watch Simulator alongside `Solstice`. Commands (`play`, `pause`, `reset`) sync over `WCSession`.
- **Unit Tests (SwiftPM)**:
  ```bash
  swift test
  ```

## GitHub Pages Deployment

Once you push this repository to `https://github.com/goriparthivamsi/solstice-ios`:

1. Open the repository on GitHub and go to **Settings → Pages**.
2. Under **Build and deployment → Source**, choose **Deploy from a branch**.
3. Select branch **`main`** and folder **`/docs`**, then click **Save**.
4. Wait ~1–2 minutes for the Pages workflow to publish.

Expected public URLs (use the Support and Privacy URLs directly in App Store Connect):

- **Landing:** `https://goriparthivamsi.github.io/solstice-ios/`
- **Support:** `https://goriparthivamsi.github.io/solstice-ios/support.html`
- **Privacy Policy:** `https://goriparthivamsi.github.io/solstice-ios/privacy.html`

> Support and Privacy contact email is configured to `gvkvy8620@gmail.com` in `docs/support.html` and `docs/privacy.html`.

## App Store Connect Submission Checklist

1. **App Icon**: Already embedded at `Solstice/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (1024×1024 RGB PNG, no alpha).
2. **App Store Connect Record**: Create the app with your matching bundle ID, SKU, Support URL, Privacy Policy URL, and privacy nutrition label (`Data Not Collected` unless you enable analytics/telemetry).
3. **CloudKit Schema**: If shipping with CloudKit sync enabled, deploy your Development schema (`FocusSession`) to Production in the CloudKit Console before TestFlight submission.
4. **Archive & Upload**:
   - In Xcode, select **Any iOS Device (arm64)**.
   - Choose **Product → Archive**, then **Distribute App → App Store Connect → Upload**.
5. **TestFlight Verification**: Confirm background audio continues while locked, Dynamic Island countdown updates properly, and WatchConnectivity wakes the companion app on physical hardware.
6. **Review Notes**: Briefly explain the procedural ambient audio mixer (`AVAudioEngine` background audio mode) so App Review verifies background playback cleanly.
