# Notes
- Phase 1: DTOs map with `toModel()` (routines: `toSummary`/`toDetail`); endpoints are `APIClient` methods returning DTOs (Endpoints.swift).
- In App files write `SafsafahCore.Category`: plain `Category` clashes with the ObjectiveC type.
- Phase 2: `SessionManager.client()` builds the APIClient; stores are UserDefaults (token too, as Android; Keychain not used). `QuizModel` and `validateApplication` are already in Core.
- Phase 3: `AppModel` (screen, cart, favorites, toast) is in the environment; scrolling pages use `ChromeScrollView`; `-screen cards` is a CI-only card gallery.
- Phase 4: `ProductRepository` (Core) owns favorites/wishlist; `app.openCatalog(filters)` calls `app.catalog.showOnly`; `userMessage(error)` for UI errors; `TrustStrip`/`TrustList` are ready.
- Phase 5: `CatalogModel` (app.catalog) + `FilterSheet`; `FlowLayout` in Components.
- Phase 6: `app.productId` opens `ProductScreen`. Share uses system ShareLink until phase 11.
- Phase 7: `CheckoutModel` (app.checkout). Set `app.authReason` to ask for sign-in; phase 8 presents the sheet from it.
- Phase 8: sign-in and account done; delete account NOT done (needs a Laravel endpoint), so the phase stays unticked.
