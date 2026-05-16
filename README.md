# 100 Challenge — iOS

A SwiftUI habit-tracker built around the **"do 100 of something"** mental model. Pick a goal (100 pushups, 100 books read, 100 days alcohol-free), track progress, and optionally sync to Apple Health.

[![Swift 6.0](https://img.shields.io/badge/swift-6.0-orange.svg)](https://swift.org)
[![iOS 18+](https://img.shields.io/badge/iOS-18.0+-blue.svg)](#)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

---

## Why "100"

Most habit trackers use streaks. Streaks reset to zero the day you miss — which makes them brittle for goals that take months. The 100-of-something frame is **cumulative**: every contribution counts, missed days don't reset the count, and the finish line is a fixed integer instead of a moving deadline.

The flip-side mode (`isReversed`) handles "less is better" goals — 100 days without smoking, 100 days under the alcohol limit — same finish line, opposite direction.

## What's in

- **SwiftUI** front-end on **iOS 18 / Swift 6** with strict concurrency.
- **SwiftData** for local persistence: `Challenge`, `ChallengeEntry`, `Club`, `ChallengeCategory`.
- **HealthKit** integration for fitness-category challenges (workout duration / steps / distance auto-counted).
- **REST backend** integration via an `actor`-based `APIClient` — token-based auth, register / login / me / logout / sync. Backend URL is configurable; default points to `localhost:3000/api`.
- **Clubs** — group challenges where members share a goal (e.g., "team of 5 running 500 km combined").

## Screens

| Screen | Purpose |
|---|---|
| `MainTabView` | Tab bar: Home / Explore / Clubs / Profile |
| `HomeView` | Active challenges, today's contribution prompt |
| `ExploreView` | Featured templates ("100 pushups", "100 books", etc.) |
| `ClubsView` | Group challenges, leaderboard |
| `ProfileView` | Stats, badges, account settings |
| `NewChallengeView` | Create challenge, pick category, optional deadline + HealthKit hook |
| `ChallengeDetailView` | Single challenge — progress, entry log, share |
| `AuthView` | Email/password login + signup |

## Stack details

```
Sources/
├── App/HundredChallengeApp.swift          # SwiftData container + entry point
├── Models/Challenge.swift                  # SwiftData @Model classes
├── Views/Screens/                          # 8 screens (above)
├── Views/Components/                       # ChallengeCard, DesignSystem
└── Services/
    ├── APIClient.swift                    # actor-based REST client + token storage
    ├── AuthManager.swift                  # session state + auth wiring
    └── HealthKitService.swift             # workout / step / distance sync
```

## Build + run

```bash
git clone https://github.com/mkzung/hundred-challenge-ios.git
cd hundred-challenge-ios
# Generate the .xcodeproj from project.yml using XcodeGen
brew install xcodegen
xcodegen generate
open HundredChallenge.xcodeproj
```

Then in Xcode: pick a simulator (iOS 18 device) → Build & Run.

### Backend config

`Sources/Services/APIClient.swift` ships pointing at `http://localhost:3000/api`. To use a real backend:

1. Either edit the `baseURL` constant directly, or
2. Move it to `Info.plist` as a string key (`BACKEND_URL`) and read it via `Bundle.main.infoDictionary` for environment-aware builds.

For local development without a backend, the app works in **offline mode** — challenges are stored in SwiftData on-device only. The auth screens gate offline access, so log in once against any working backend (or stub `AuthManager.isAuthenticated = true` in DEBUG).

## Tests

```bash
xcodebuild test -scheme HundredChallenge -destination 'platform=iOS Simulator,name=iPhone 15,OS=18.0'
```

Tests cover `Challenge` model invariants (progress calculation, reversed-mode semantics, completion threshold).

## Design

- Light/dark adaptive via `DesignSystem.swift` (no hardcoded colors)
- All numeric inputs use `.numberPad` keyboards
- HealthKit prompt is opt-in per-challenge, not app-wide

## License

MIT — see [LICENSE](LICENSE).

---

*Built by [Max Gorbuk](https://github.com/mkzung) — CS founder, Researcher at Stanford GSB Venture Capital Initiative.*
