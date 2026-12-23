# Notes
- Phase 1: DTOs map with `toModel()` (routines: `toSummary`/`toDetail`); endpoints are `APIClient` methods returning DTOs (Endpoints.swift).
- In App files write `SafsafahCore.Category`: plain `Category` clashes with the ObjectiveC type.
- Phase 2: `SessionManager.client()` builds the APIClient; stores are UserDefaults (token too, as Android; Keychain not used). `QuizModel` and `validateApplication` are already in Core.
