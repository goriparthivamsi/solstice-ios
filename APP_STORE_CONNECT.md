# Solstice — App Store Connect Metadata & Submission Sheet

Use these verified fields when creating the App Store Connect record for **Solstice**.

## App Record

| Field | Value |
| --- | --- |
| **App Name** | Solstice |
| **Subtitle** | Circadian Focus & Ambient Rhythm |
| **Bundle ID** | `com.vamsigoriparthi.solstice` |
| **Watch App Bundle ID** | `com.vamsigoriparthi.solstice.watchkitapp` |
| **Widget Extension Bundle ID** | `com.vamsigoriparthi.solstice.widget` |
| **Watch Widget Bundle ID** | `com.vamsigoriparthi.solstice.watchkitapp.widget` |
| **SKU** | `SOLSTICE-IOS-2026` |
| **Primary Category** | Productivity |
| **Secondary Category** | Health & Fitness |
| **Version** | `1.0.0` (Build `1`) |
| **Support URL** | `https://goriparthivamsi.github.io/solstice-ios/support.html` |
| **Privacy Policy URL** | `https://goriparthivamsi.github.io/solstice-ios/privacy.html` |
| **Marketing URL** | `https://goriparthivamsi.github.io/solstice-ios/` |
| **Support Email** | `gvkvy8620@gmail.com` |
| **Privacy Nutrition Label** | **Data Not Collected** (local-first SwiftData + private CloudKit container) |
| **App Icon** | `Solstice/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (1024×1024 opaque RGB PNG, no alpha) |

## Keywords (≤ 100 chars)

`focus,timer,pomodoro,circadian,ambient,soundscape,spatial audio,deep work,rhythm,watch,breathing`

## Promotional Text (≤ 170 chars)

Focus in rhythm with the light. Pair a breathing 3D Liquid Glass orb, procedural spatial soundscapes, and circadian insights across iPhone and Apple Watch.

## Description

Solstice is a calm, local-first circadian focus timer and ambient rhythm companion designed for iOS and Apple Watch.

- **Circadian Energy Ring & Adaptive Liquid Glass:** Surfaces shift naturally across Dawn, Daylight, Golden Hour, Twilight, and Night windows so your workspace softens before evening rest.
- **Breathing 3D Focus Orb:** A custom Metal shader renders a refractive Liquid Glass sphere synced to a gentle inhale/exhale rhythm with Core Haptics pulse cues.
- **Procedural 3D Spatial Soundscapes:** Mix Soft Rain, Warm Vinyl, and Alpine Wind in real time using Apple's `AVAudioEngine` and HRTF spatial audio—synthesized on-device with zero network streaming.
- **Rhythm Insights:** Track weekly focus hours, streaks, wind-down cadence, and peak circadian windows with Swift Charts.
- **Dynamic Island, Live Activities, StandBy & Apple Watch:** Glanceable countdowns and interactive Pause/End controls right from the Dynamic Island, Lock Screen, StandBy, and your paired Apple Watch with Taptic Engine feedback.
- **Private by Design:** No accounts, no ads, and no tracking. Focus history stays local with SwiftData and syncs privately through your own Apple iCloud container.

## CloudKit Production Schema Checklist

Before uploading to TestFlight / App Store:
1. Open [CloudKit Console](https://icloud.developer.apple.com/) and select `iCloud.com.vamsigoriparthi.solstice`.
2. Verify the `FocusSession` record type exists in **Development** (populated automatically on first session completion).
3. Click **Deploy Schema Changes…** to deploy the schema to **Production**.

## App Review Notes

> **Background Audio Mode Explanation:** Solstice includes an on-device procedural ambient soundscape synthesizer built on `AVAudioEngine` and `AVAudioEnvironmentNode` (Soft Rain, Warm Vinyl, and Alpine Wind). Background audio (`UIBackgroundModes: audio`) keeps these user-initiated focus soundscapes playing seamlessly when the user locks their device or switches apps during a timed focus session. No microphone access is requested and no audio is recorded or streamed.
>
> **No Account Required:** Solstice works immediately offline using local SwiftData storage with optional automatic private CloudKit sync via the user's Apple Account.
