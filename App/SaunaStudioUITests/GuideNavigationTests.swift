import XCTest
import XCUIAutomation

final class GuideNavigationTests: XCTestCase {
    @MainActor
    func testVisitGuides() {
        continueAfterFailure = false
        let device = XCUIDevice.shared
        let original = device.orientation
        defer { device.orientation = original == .unknown ? .portrait : original }
        device.orientation = .portrait
        let app = XCUIApplication()
        app.launch()
        let first = app.descendants(matching: .any)["guide.privateSauna"]
        XCTAssertTrue(first.waitForExistence(timeout: 10))
        capture("Index", in: app)
        for key in ["privateSauna", "sharedSauna", "dayTent", "overnightTent", "combinedVisit"] {
            let link = app.descendants(matching: .any)["guide." + key]
            if !link.isHittable { app.swipeUp() }
            XCTAssertTrue(link.waitForExistence(timeout: 5))
            link.tap()
            let detail = app.staticTexts["detail." + key]
            XCTAssertTrue(detail.waitForExistence(timeout: 5))
            if key == "privateSauna" {
                capture("Detail", in: app)
                device.orientation = .landscapeLeft
                XCTAssertTrue(detail.waitForExistence(timeout: 5))
                XCTAssertGreaterThan(app.frame.width, app.frame.height)
            }
            if !link.exists {
                app.navigationBars.buttons.firstMatch.tap()
                XCTAssertTrue(link.waitForExistence(timeout: 5))
            }
            if key == "privateSauna" {
                XCTAssertTrue(link.isHittable)
                device.orientation = .portrait
                XCTAssertTrue(first.waitForExistence(timeout: 5))
                XCTAssertLessThan(app.frame.width, app.frame.height)
            }
        }
    }

    @MainActor
    private func capture(_ name: String, in app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
