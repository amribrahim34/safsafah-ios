# Safsafah — iOS app

Native SwiftUI app for **Safsafah** (صفصافة), ported from the Android app and using the same [Safsafah Laravel API](../safsafah-laravel). Arabic by default, English available. iOS 17+.

## Layout

| Folder | What is in it |
|---|---|
| `App/` | SwiftUI: composition, design system, one folder per feature |
| `Core/` | Swift package with networking, models, stores and rules (no SwiftUI, tested on Linux) |
| `UITests/` | UI tests that run against a fake server |
| `docs/` | [Architecture](docs/ARCHITECTURE.md), [plan](docs/PLAN.md), notes |

## Working on it

```bash
scripts/check.sh              # Core tests + syntax check (works on Linux)
scripts/ci.sh "message"       # check, commit, push to main and wait for CI
xcodegen generate             # on a Mac: create Safsafah.xcodeproj
```

GitHub Actions builds the app, takes screenshots and runs the UI tests on every push to `main`.

Sold-out products offer "Notify me when available" (email; push will come with the Apple developer account).

## Not done yet

- Account deletion inside the app (phase 8 is still open).
- Release: Firebase, privacy manifest, TestFlight (needs a paid Apple account).
- The gift wheel is not ported; Google sign-in was left out of v1.

This repository is public: never commit keys or tokens.
