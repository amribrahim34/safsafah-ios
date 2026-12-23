# Architecture

Two parts, and dependencies only point from the first to the second.

## App (SwiftUI, iOS only)

| Folder | What goes there |
|---|---|
| `Composition/` | `AppModel` builds every object once. `AppRouter` (navigation and sheets), `CartModel`, `FavoritesModel`. |
| `DesignSystem/` | Colors, fonts, buttons, fields, chips, cards, banners, pager. Change a look here, once. |
| `Features/<Name>/` | One screen per folder, split into small views, one job each. |

Views take only what they use from the environment (`AppRouter`, `CartModel`, `FavoritesModel`, `ToastState`);
`AppModel` is for feature stores and actions that touch several of these.

## Core (Swift package, no SwiftUI, tested on Linux)

| Folder | What goes there |
|---|---|
| `Networking/` | `APIClient`, endpoints, response envelopes. |
| `DTO/` | What the server sends. Every field optional except ids; `toModel()` sets defaults. |
| `Models/` | What the app works with. |
| `Repositories/` | Calls that return models. `Services.swift` has the protocols the flows depend on. |
| `Stores/` | What is kept on the phone: session, cart, favorites. |
| `Features/<Name>/` | Rules and flows: `CheckoutFlow`, `CollaboratorFlow`, `QuizModel`, validation. |
| `Support/` | Language, money, links, text helpers. |

## A screen with behavior

1. A flow in `Core` holds a `state` struct and does the work against a protocol.
2. A store in the app (`CheckoutStore`, `CollaboratorStore`, `QuizStore`) mirrors `state` so SwiftUI redraws.
3. Views read the state and call the store. Tests hand the flow a fake service.

## Rules

- Logic goes in `Core` with a test. If a view needs an `if` about money or validity, it belongs there.
- No colors, buttons or text fields defined inside a screen: use or extend `DesignSystem/`.
- Texts are `L("عربي", "English")`, copied exactly from the Android app.
- Check with `scripts/check.sh`; the iOS build and screenshots run on GitHub.

## UI tests

`UITests/` taps through the main flows on a simulator in CI. The app is launched with `-uitest YES`, which
empties its storage and answers every API call from `Core/.../Testing/FakeServer.swift`, so nothing reaches
production. A new API call in a tested flow needs an answer there. Failure screenshots land in `out/`.

## Analytics

Report through `Analytics` with an `AnalyticsEvent` (GA4 names, as on Android). A destination is an
`AnalyticsSink`, chosen in `Composition/AnalyticsSetup`. PostHog is on when the build is given
`POSTHOG_KEY` (and `POSTHOG_HOST` for the EU cloud); UI tests never send.
