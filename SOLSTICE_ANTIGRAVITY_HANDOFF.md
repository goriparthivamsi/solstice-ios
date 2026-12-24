# Solstice — Antigravity Execution Handoff

**Project:** Solstice (Circadian Focus & Ambient Rhythm for iOS 26 / watchOS / WidgetKit)  
**Owner / GitHub Account:** `goriparthivamsi`  
**Target Repository:** `https://github.com/goriparthivamsi/solstice-ios` (Public, empty, created)  
**Bundle ID Prefix:** `com.vamsigoriparthi.solstice`  
**App Group:** `group.com.vamsigoriparthi.solstice`  
**iCloud Container:** `iCloud.com.vamsigoriparthi.solstice`  
**Prepared:** December 23, 2026

> **Safety Rule:** Do **NOT** modify, push to, or touch any existing repositories under `goriparthivamsi` (such as `certagility`). Operate strictly inside `solstice-ios`.

---

## 1. Archive Contents

Unzip `solstice-ios-handoff.zip` to find:

```text
solstice-ios-handoff/
├── SOLSTICE_ANTIGRAVITY_HANDOFF.md          # This complete execution guide
├── design-references/
│   ├── screen-1-home-dashboard.jpg          # Home Dashboard / Circadian Energy Ring
│   ├── screen-2-active-focus.jpg            # Active Focus / Breathing Orb & Spatial Mixer
│   ├── screen-3-rhythm-insights.jpg         # Rhythm Insights / Swift Charts & Peak Windows
│   └── app-icon-2k.jpg                      # 2K full-bleed eclipse glass ring icon source
└── solstice-ios/                            # Complete Swift 6 / SwiftUI starter project
    ├── SOLSTICE_ANTIGRAVITY_HANDOFF.md      # Mirror copy inside repo root
    ├── project.yml                          # XcodeGen multi-target specification
    ├── Package.swift                        # SwiftPM manifest for SolsticeCore + unit tests
    ├── README.md                            # Xcode setup, Simulator testing, Pages & ASC guide
    ├── docs/                                # GitHub Pages static site (main / /docs)
    │   ├── .nojekyll
    │   ├── index.html
    │   ├── support.html
    │   ├── privacy.html
    │   ├── styles.css
    │   └── assets/app-icon.jpg              # 512x512 progressive JPEG web icon
    ├── Shared/SyncPayload.swift             # WatchConnectivity Codable sync contract
    ├── Solstice/                            # iOS 26 main app target
    │   ├── App/                             # SolsticeApp.swift, Info.plist, Solstice.entitlements
    │   ├── Assets.xcassets/AppIcon.appiconset/AppIcon.png  # 1024x1024 opaque PNG (no alpha)
    │   ├── Audio/SpatialSoundscapeEngine.swift
    │   ├── DesignSystem/                    # LiquidGlassTheme.swift, FloatingPillTabBar.swift, Typography.swift
    │   ├── Models/                          # CircadianPhase, FocusSession, SoundscapeTrack, FocusActivityAttributes
    │   ├── Services/                        # FocusTimerStore, LiveActivityController, WatchConnectivityManager
    │   ├── Shaders/BreathingOrb.metal       # Stitchable SwiftUI Metal shader
    │   └── Views/                           # RootTabView, Focus/, Soundscape/, Rhythm/, Settings/
    ├── SolsticeWatch/                       # Minimal watchOS companion target
    ├── SolsticeWidget/                      # Home Screen widget + Live Activity / Dynamic Island target
    └── Tests/SolsticeCoreTests/             # Swift Testing (@Test) suite
```

---

## 2. Visual Design System & Exact Color Parity

Match the attached concept screens in `design-references/` and the semantic palette tokens mirrored in `docs/styles.css`:

| Surface / Mockup | Gradient & Key Accent Tokens |
| --- | --- |
| **Screen 1 — Home Dashboard** (`screen-1-home-dashboard.jpg`) | Deep obsidian-indigo (`#090B1A` / `#0B0D1F`) → warm amber glow (`#F29D4B` / `#F7C57C`) → twilight violet (`#4B2D6F`) |
| **Screen 2 — Active Focus** (`screen-2-active-focus.jpg`) | Deep ocean-teal (`#061A24`) → twilight-indigo aurora (`#142646`) with luminous cyan orb glow (`#5CE1E6` / `#87D6FF`) |
| **Screen 3 — Rhythm Insights** (`screen-3-rhythm-insights.jpg`) | Midnight-plum (`#1D132E`) → soft-peach glow (`#E89B82`) with amber (`#F7B955`) → coral (`#F0806E`) → violet (`#9B72F2`) spline accents |
| **Web Parity (`docs/styles.css`)** | Mirrors all three screen tokens as CSS custom properties (`--obsidian-indigo`, `--amber-glow`, `--violet-twilight`, `--ocean-teal-deep`, `--cyan-glow`, `--midnight-plum`, `--soft-peach`, `--spline-*`) with `--glass-border-top` specular highlights and `backdrop-filter: blur(26–28px) saturate(160%)`. |

- **Refractive Translucent Glass Surfaces:** Frosted glass cards (`cornerRadius: 24–28`, continuous curve) with directional top-left specular edge highlights, subtle chromatic dispersion along bright rims, and soft inner shadows. On Xcode 26 SDK / iOS 26, upgrade `.fill(.ultraThinMaterial)` inside `LiquidGlassCardModifier` to native `.glassEffect(.regular.interactive(), in: shape)` with an iOS 18+ fallback.
- **Floating Detached Pill Tab Bar:** Translucent floating capsule anchored above the home indicator with a magnified glass selection lens and spring `matchedGeometryEffect` transitions across tabs.
- **Typography & Accessibility:** SF Pro / system rounded display typography (`monospacedDigit()` on all countdown timers and metrics), WCAG contrast on glass overlays, and `@Environment(\.accessibilityReduceMotion)` / CSS `prefers-reduced-motion` support.

---

## 3. Screen-by-Screen Design Breakdown

### Screen 1 — Home Dashboard (`design-references/screen-1-home-dashboard.jpg`)
- **Dynamic Island:** Compact mini audio waveform (left) + live amber countdown timer `24:18` (right).
- **Header:** Greeting (`Good evening`), date (`Tue, Dec 23`), circular glass profile button (top right).
- **Hero Circadian Energy Ring:** Glowing translucent glass ring transitioning warm amber to twilight violet around `Peak Focus`, large bold `84%`, and subtitle `Circadian Peak · 2h remaining` with subtle floating bokeh sparkles.
- **Quick-Launch Glass Tiles (2-column):**
  - Left: Amber play button, `Deep Work`, `45m`.
  - Right: Violet waveform button, `Rain + Tape`, `Ambient Focus`.
- **Up Next Timeline Card:** Horizontal translucent card with subtle progress dots/track showing `System Design · 7:30 PM` and `Wind Down · 9:45 PM`.
- **Floating 4-Tab Pill Bar:** Sun (active with glowing amber lens), Timer, Chart, Sliders.

### Screen 2 — Active Focus Session (`design-references/screen-2-active-focus.jpg`)
- **Backdrop:** Ocean-teal to deep twilight aurora mesh gradient.
- **Dynamic Island:** Glowing cyan dot + mini waveform + `Deep Work`.
- **Top Chrome:** Circular glass back button (`<`), spaced uppercase `SOLSTICE` title, circular glass mixer/settings button.
- **Breathing 3D Liquid Glass Sphere Orb (`Solstice/Shaders/BreathingOrb.metal`):**
  - Translucent refractive sphere with swirling cyan/white caustic light ribbons and gentle organic breathing wobble synced to breath cadence.
  - Centered spring-physics countdown timer (`24:18`) with subtitle `Deep Work · Session 2 of 4`.
  - Pair with **Core Haptics** pulse cues synced to inhale/exhale transitions and session milestones.
- **Floating Spatial Soundscape Glass Sheet:**
  - Live `AVAudioEngine` + `AVAudioEnvironmentNode` (HRTF-HQ) procedural mixer sliders:
    - `Soft Rain` — `80%` (luminous cyan fill + glass thumb)
    - `Warm Vinyl` — `50%` (warm amber/cream fill + glass thumb)
    - `Alpine Wind` — `15%` (muted slate fill + glass thumb)
- **Transport Controls:** Dual tactile circular glass buttons centered below the sheet: cyan-rimmed **Pause** and coral-red-rimmed **End**.

### Screen 3 — Rhythm Insights (`design-references/screen-3-rhythm-insights.jpg`)
- **Backdrop:** Midnight-plum to soft-peach atmospheric glow.
- **Header:** `Solstice / Rhythm` (left) + Liquid Glass segmented toggle `Day | Week | Month` (right, glowing pill on active segment).
- **Primary Chart Card (Swift Charts):**
  - Large total (`18.4 hrs`) + green delta pill (`+14% deep focus vs last week`).
  - Smooth glowing spline line + soft translucent area gradient transitioning **amber (M–W) → coral/peach (T–F) → violet (S–S)** with glowing data point dots.
- **Metric Tiles (2-column):**
  - Left: Flame icon + circular dotted ring, `12 Days`, `Current Streak`.
  - Right: Crescent moon icon + partial violet ring, `9:30 PM`, `Wind Down`.
- **Peak Windows Card:** Horizontal glowing glass segmented progress bars:
  - `Morning` (`7:30 AM - 10:00 AM`) — warm amber bar, `84%`
  - `Afternoon` (`2:15 PM - 4:45 PM`) — coral/peach bar, `72%`
  - `Evening` (`8:00 PM - 9:45 PM`) — twilight violet bar, `48%`
- **Floating Pill Tab Bar:** Home, Chart (active with magnified glass lens), Calendar, Profile.

### App Icon (`design-references/app-icon-2k.jpg` → `Solstice/Assets.xcassets/AppIcon.appiconset/AppIcon.png`)
- Full-bleed edge-to-edge 2K eclipse ring + translucent refractive crescent orb (warm golden amber inner rim on the left, iridescent cyan/violet twilight glass on the right) designed for iOS automatic corner masking.
- Already converted and embedded at **1024×1024 opaque RGB PNG (no alpha channel)** in `AppIcon.appiconset/AppIcon.png` and wired into `Contents.json`.
- Web-optimized 512×512 progressive JPEG copy lives at `docs/assets/app-icon.jpg`.

---

## 4. Dynamic Island, Live Activities & StandBy

- **Shared State (`App Group UserDefaults`):** Use `group.com.vamsigoriparthi.solstice` to share live timer snapshot keys (`isRunning`, `endDate`, `remainingSeconds`, `phaseRawValue`, `sessionTitle`, `dominantSoundscape`) between the main app, Home Screen widgets, Live Activities, and StandBy.
- **Dynamic Island Presentations (`SolsticeWidget/SolsticeLiveActivityWidget.swift`):**
  - **Compact Leading / Trailing (Home context):** Mini animated audio waveform on the leading edge + amber `monospacedDigit()` countdown timer (`24:18`) on the trailing edge.
  - **Compact Mode (Focus context):** Glowing cyan dot + subtle waveform paired with `Deep Work` session label.
  - **Minimal View:** Single glowing circadian orb/phase glyph tinted to the active phase (`accentColor`).
  - **Expanded Dynamic Island:** Leading phase icon + label, trailing live countdown (`timerInterval: ... countsDown: true`), bottom glowing progress bar, and interactive **Pause / End** buttons wired via **`LiveActivityIntent` (App Intents)** so users can control focus directly from the Island without foregrounding the app.
- **Lock Screen Live Activity Card:** Full-width Liquid Glass card tinted with the active circadian gradient (`primaryColor` → `secondaryColor`), subtle specular top border, session title, soundscape label, and live countdown timer.
- **StandBy Mode:** High-contrast, large-scale glanceable clock/countdown + glowing circadian energy ring optimized for bedside/desk landscape orientation with low-glare twilight/night amber hues.
- **ActivityKit Lifecycle (`Solstice/Services/LiveActivityController.swift`):**
  - **Start:** `Activity.request(attributes:content:pushType: nil)` when a focus block begins (guarded by `ActivityAuthorizationInfo().areActivitiesEnabled`).
  - **Update:** `await activity.update(content)` on pause, resume, soundscape switch, or phase shift with an accurate `staleDate`.
  - **End:** `await activity.end(content, dismissalPolicy: .immediate)` on reset or session completion.

---

## 5. Apple watchOS Integration

- **Live Bidirectional `WatchConnectivity` (`Shared/SyncPayload.swift` + `WatchConnectivityManager` / `WatchConnectivityClient`):**
  - Instantaneous mirroring of `start`, `pause`, `reset`, `end`, and `requestSnapshot` commands between iPhone and Apple Watch via `sendMessage(_:replyHandler:errorHandler:)` when `isReachable == true`.
  - Graceful background fallback via `updateApplicationContext(_:)` so the Watch stays synced even when the iPhone screen is locked or unreachable.
- **Taptic Engine Wrist Haptics:**
  - Trigger crisp watchOS haptics (`WKInterfaceDevice.current().play(...)`) on session start (`.start`), inhale/exhale breathing milestones (`.click`), and block completion (`.success`).
- **Background History, Streaks & Circadian Energy Ring Sync:**
  - Historical `FocusSession` logs, streaks, and circadian energy ring metrics sync across iPhone, iPad, Mac, and Apple Watch via local-first **SwiftData + private CloudKit**.
- **Watch Face Complications & Smart Stack Widgets:**
  - Expose circular/corner complications and Smart Stack widget timelines showing the current circadian energy ring percentage, phase icon, and active countdown timer.
- **Optional HealthKit Integration:**
  - Opt-in read access for **Sleep Analysis** and **Mindfulness Minutes** to refine circadian peak focus window predictions. Request explicit system permission with clear `NSHealthShareUsageDescription` / `NSHealthUpdateUsageDescription` copy; never sell or share health data.

---

## 6. Architecture, Data Storage & Cost Decisions

| Concern | Decision | Cost |
| --- | --- | --- |
| **Remote Backend DB** | **None needed at launch.** Avoid Postgres/Supabase until social rooms, leaderboards, or Android/web apps are requested. | $0 |
| **Local-First Storage** | **SwiftData** (SQLite-backed) for `FocusSession` logs, presets, soundscape mixes, and daily rollups. CloudKit-safe schema (no `@Attribute(.unique)`, defaults on all non-optionals). | $0 |
| **Live Timer / Extensions** | **App Group `UserDefaults`** (`group.com.vamsigoriparthi.solstice`) + ActivityKit `FocusActivityAttributes` sharing live timer state with Widgets, Dynamic Island, Live Activities, and StandBy. | $0 |
| **Multi-Device Sync** | **CloudKit Private Database** (`iCloud.com.vamsigoriparthi.solstice`) syncing iPhone, iPad, Mac, and Watch history. Counts against each user's iCloud quota. | $0 |
| **Developer Account** | User already has an active Apple Developer Program / App Store Connect account for TestFlight and submission. | $0 additional |

---

## 7. GitHub Repository & GitHub Pages

- **Remote Repo:** `https://github.com/goriparthivamsi/solstice-ios` (already created, public, empty).
- **Clone URL:** `https://github.com/goriparthivamsi/solstice-ios.git`
- **GitHub Pages Source:** Branch `main`, folder `/docs` (with `docs/.nojekyll` present).
- **Visual Parity & Badge:** All `docs/` pages match the Liquid Glass aesthetic (`docs/styles.css` includes exact hex tokens for Home, Focus, and Insights, refractive glass card borders/specular highlights, and floating pill navigation) and display **"Coming soon to the App Store"**.
- **Expected Public URLs (not live until pushed and enabled):**
  - Landing: `https://goriparthivamsi.github.io/solstice-ios/`
  - Support: `https://goriparthivamsi.github.io/solstice-ios/support.html`
  - Privacy Policy: `https://goriparthivamsi.github.io/solstice-ios/privacy.html`
- **HTTP 200 Verification:** After enabling Pages, run:
  ```bash
  for url in \
    https://goriparthivamsi.github.io/solstice-ios/ \
    https://goriparthivamsi.github.io/solstice-ios/support.html \
    https://goriparthivamsi.github.io/solstice-ios/privacy.html; do
    echo "$url -> $(curl -s -o /dev/null -w '%{http_code}' "$url")"
  done
  ```
- **Required Placeholder Replacement:** Before App Store submission, replace **`support@solsticeapp.example`** and **`privacy@solsticeapp.example`** inside `docs/support.html` and `docs/privacy.html` with the user's real email inbox.

---

## 8. Executable Step-by-Step Checklist for Antigravity (macOS)

1. **Inspect & Verify Workspace**
   - Unpack `solstice-ios-handoff.zip`, inspect `solstice-ios/` and verify all 4 files exist in `design-references/`.
   - Confirm `Solstice/Assets.xcassets/AppIcon.appiconset/AppIcon.png` is 1024×1024 RGB with no alpha channel.
   - Confirm no existing repos (e.g., `certagility`) are touched.

2. **Collect Support / Privacy Email**
   - Ask the user for their real support & privacy contact email address.
   - Replace `support@solsticeapp.example` in `docs/support.html` and `privacy@solsticeapp.example` in `docs/privacy.html`.

3. **Push to GitHub & Activate GitHub Pages**
   - From inside `solstice-ios/`:
     ```bash
     git init -b main   # skip if .git already exists
     git add .
     git commit -m "Solstice iOS 26 project, AppIcon, GitHub Pages, and handoff docs"
     git remote add origin https://github.com/goriparthivamsi/solstice-ios.git
     git push -u origin main
     ```
   - Open `https://github.com/goriparthivamsi/solstice-ios/settings/pages` → **Deploy from a branch** → Branch **`main`**, folder **`/docs`** → **Save**.
   - Wait 1–2 minutes and verify HTTP `200` on all 3 URLs using the curl check in Section 7.

4. **Generate Xcode Project**
   - Check Xcode (`xcodebuild -version`) and install XcodeGen if needed (`brew install xcodegen`).
   - Run:
     ```bash
     cd solstice-ios
     xcodegen generate
     open Solstice.xcodeproj
     ```

5. **Configure Signing & Capabilities**
   - Select the user's Apple Developer Team on `Solstice`, `SolsticeWidget`, and `SolsticeWatch`.
   - Verify capabilities & entitlements:
     - **App Groups:** `group.com.vamsigoriparthi.solstice`
     - **iCloud / CloudKit:** `iCloud.com.vamsigoriparthi.solstice`
     - **Background Modes:** Audio, Remote notifications
     - **Live Activities:** `NSSupportsLiveActivities = YES`
     - **HealthKit** (if enabling optional sleep/mindfulness read access; add usage descriptions).

6. **Build All Targets & Fix Any SDK Mismatches**
   - Build `Solstice` (iOS Simulator), `SolsticeWidget`, and `SolsticeWatch` (watchOS Simulator) with Swift 6 strict concurrency enabled.
   - Fix any iOS 26 / Xcode 26 API signature differences, Metal shader warnings, or concurrency diagnostics.
   - Add `LiveActivityIntent` Pause/End handlers in `SolsticeWidget` and StandBy-friendly sizing for the Lock Screen/StandBy family.
   - Optionally adopt native `.glassEffect(...)` where targeting iOS 26+.

7. **Test & Visually Align Against `design-references/`**
   - Run `swift test` (for `Package.swift` / `SolsticeCoreTests`) and Xcode unit tests.
   - Launch iOS and paired watchOS Simulators, verify:
     - Screen 1 (`screen-1-home-dashboard.jpg`): circadian ring, quick-launch tiles, `Up Next` timeline, floating pill bar, Dynamic Island (`24:18` compact).
     - Screen 2 (`screen-2-active-focus.jpg`): Metal breathing orb, `AVAudioEngine` soundscape sliders (Soft Rain / Warm Vinyl / Alpine Wind), Pause & End glass buttons, Core Haptics cues.
     - Screen 3 (`screen-3-rhythm-insights.jpg`): `Day/Week/Month` toggle, glowing Swift Charts spline area chart, streak & wind-down tiles, `Peak Windows` bars.
     - Dynamic Island expanded/minimal, Lock Screen Live Activity, StandBy landscape glance, Watch bidirectional sync + Taptic Engine haptics, complications & Smart Stack widgets.
   - Capture clean Simulator screenshots sized for App Store Connect.

8. **Prepare App Store Connect Metadata**
   - Bundle ID, SKU, App Name (`Solstice`), Subtitle, Description, Keywords.
   - Support URL: `https://goriparthivamsi.github.io/solstice-ios/support.html`
   - Privacy Policy URL: `https://goriparthivamsi.github.io/solstice-ios/privacy.html`
   - Privacy Nutrition Label: **Data Not Collected** (unless optional telemetry is added later).
   - App Icon: 1024×1024 opaque PNG already embedded.
   - Deploy CloudKit Development schema (`FocusSession`) to Production in CloudKit Console.
   - Add review note explaining `AVAudioEngine` procedural background audio synthesis.

9. **Final Sign-Off Gate**
   - **PAUSE and ask Vamsi for explicit confirmation** before archiving/uploading to TestFlight or submitting the final build to App Store Connect.
