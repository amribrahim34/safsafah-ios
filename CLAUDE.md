# safsafah-ios
Native SwiftUI port of the Android app.
`K` = `../safsafah kotlin app/app/src/main/java/com/example` (quote it; read-only, never edit).

- The Kotlin code at K is the only spec: same behavior, texts, colors, API. Ignore its README, it is outdated.
- One phase of docs/PLAN.md per session. Read only the files it lists. Then tick it, add 3 lines at most to docs/NOTES.md, stop.
- Use only scripts/check.sh and scripts/ci.sh, never raw logs. Batch fixes before running CI. Stop after the same error 3 times.
- Logic, DTOs and tests in Core. SwiftUI and thin @Observable view models in App/Features/<Name>/. No `import Observation` in Core. Structure and rules: docs/ARCHITECTURE.md.
- DTO fields are optional except id, defaults go in toModel(), prices are Num.
- Copy Arabic and English texts exactly. Digits are 0-9. Leading/trailing only. No letter spacing. No third-party packages except Firebase in the last phase.
- Never call POST or DELETE on production from tests or CI: orders/guest creates a real order. Use URLProtocol stubs.
- The repo is public: never commit keys or tokens.
