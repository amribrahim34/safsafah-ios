import XCTest

/// Starts the app empty, on the fake server, and offers the few gestures the tests need.
class UITestCase: XCTestCase {
    let app = XCUIApplication()

    override func setUp() {
        continueAfterFailure = false
    }

    func launch(screen: String = "home", language: String = "en", onboarding: Bool = false) {
        app.launchArguments = ["-uitest", "YES", "-screen", screen, "-lang", language,
                               "-onboarding.seen", onboarding ? "NO" : "YES"]
        app.launch()
    }

    /// What went wrong, as a picture and the screen's element tree, for CI to collect.
    override func tearDown() {
        guard let folder = ProcessInfo.processInfo.environment["SHOTS_DIR"],
              (testRun?.failureCount ?? 0) > 0 else { return }
        let file = name.components(separatedBy: " ").last?.trimmingCharacters(in: CharacterSet(charactersIn: "]")) ?? "test"
        let base = URL(fileURLWithPath: folder).appendingPathComponent("failed-\(file)")
        try? app.screenshot().pngRepresentation.write(to: base.appendingPathExtension("png"))
        try? app.debugDescription.write(to: base.appendingPathExtension("txt"), atomically: true, encoding: .utf8)
    }

    /// Saves what is on screen for CI to collect, after giving pictures and animations a moment.
    func capture(_ name: String) {
        guard let folder = ProcessInfo.processInfo.environment["SHOTS_DIR"] else { return }
        Thread.sleep(forTimeInterval: 2)
        let file = URL(fileURLWithPath: folder).appendingPathComponent("tour-\(name).png")
        try? app.screenshot().pngRepresentation.write(to: file)
    }

    func text(_ label: String) -> XCUIElement { app.staticTexts[label].firstMatch }
    func button(_ label: String) -> XCUIElement { app.buttons[label].firstMatch }

    func see(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), "missing \(element)", file: file, line: line)
    }

    /// Waits for the element, scrolls until it can be touched, then taps it.
    func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        see(element, file: file, line: line)
        for _ in 0..<5 where !element.isHittable { app.swipeUp() }
        element.tap()
    }

    /// The system may offer to remember what was just typed, over the app.
    func declineToSavePassword() {
        let notNow = app.buttons["Not Now"]
        if notNow.waitForExistence(timeout: 3) { notNow.tap() }
    }

    func tab(_ screen: String) { tap(app.buttons["tab.\(screen)"]) }

    /// A field found by its label, single line or growing.
    func type(_ value: String, into label: String, file: StaticString = #filePath, line: UInt = #line) {
        let single = app.textFields[label].firstMatch
        let field = single.waitForExistence(timeout: 2) ? single : app.textViews[label].firstMatch
        tap(field, file: file, line: line)
        field.typeText(value)
    }
}
