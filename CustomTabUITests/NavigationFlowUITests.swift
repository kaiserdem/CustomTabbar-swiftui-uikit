//
//  NavigationFlowUITests.swift
//  CustomTabUITests
//

import XCTest

/// End-to-end smoke test of the navigation scenarios the sample exists for:
/// push inside a tab, deep link into another tab, tab switch through the custom
/// tab bar, and interactive back swipe staying in sync with the router.
///
/// Set `SCREENSHOT_DIR` (as `TEST_RUNNER_SCREENSHOT_DIR` for `xcodebuild`) to also
/// save README screenshots and slow the flow down for screen recording.
final class NavigationFlowUITests: XCTestCase {
    private var app: XCUIApplication!
    private let screenshotDirectory = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"]

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    @MainActor
    func testNavigationTour() throws {
        // Main root with the tab bar.
        XCTAssertTrue(app.staticTexts["Main"].waitForExistence(timeout: 5))
        assertSelected(app.buttons["Main"])
        capture("01-main")

        // Push inside the tab: the route carries a typed parameter.
        app.buttons["Screen details"].tap()
        XCTAssertTrue(app.staticTexts["Item #1"].waitForExistence(timeout: 2))
        capture("02-details")

        // Deep link from Main details into Lobby → Lobby details.
        app.buttons["Lobby: details in another tab"].tap()
        XCTAssertTrue(app.staticTexts["Lobby details"].waitForExistence(timeout: 2))
        capture("03-deep-link")

        // Back button returns to the Lobby root and the tab bar comes back.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.staticTexts["Lobby"].waitForExistence(timeout: 2))
        assertSelected(app.buttons["Lobby"])

        // Centre tab through the custom tab bar.
        app.buttons["Menu"].tap()
        XCTAssertTrue(app.staticTexts["Menu"].waitForExistence(timeout: 2))
        pause(0.6) // let the centre-button animation finish
        capture("04-menu")

        // Deep link into Profile details, then go back with an interactive swipe.
        app.buttons["Profile details"].tap()
        XCTAssertTrue(app.staticTexts["Profile details"].waitForExistence(timeout: 2))
        pause()
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: end)
        XCTAssertTrue(app.staticTexts["Profile"].waitForExistence(timeout: 2))
        assertSelected(app.buttons["Profile"])

        // Main kept its own stack: it still shows the details screen pushed earlier.
        app.buttons["Main"].tap()
        XCTAssertTrue(app.staticTexts["Item #1"].waitForExistence(timeout: 2))
        pause()
    }

    // MARK: - Helpers

    /// Waits for a tab bar button to report the `.selected` trait (the tab bar
    /// fades back in only after a navigation transition finishes).
    private func assertSelected(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        let selected = NSPredicate(format: "isSelected == true")
        let expectation = XCTNSPredicateExpectation(predicate: selected, object: element)
        let result = XCTWaiter().wait(for: [expectation], timeout: 3)
        XCTAssertEqual(result, .completed, "\(element) is not selected", file: file, line: line)
    }

    private func pause(_ seconds: TimeInterval = 1.0) {
        guard screenshotDirectory != nil else { return }
        Thread.sleep(forTimeInterval: seconds)
    }

    private func capture(_ name: String) {
        pause()
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        guard let screenshotDirectory else { return }
        let url = URL(fileURLWithPath: screenshotDirectory).appendingPathComponent("\(name).png")
        try? screenshot.pngRepresentation.write(to: url)
    }
}
