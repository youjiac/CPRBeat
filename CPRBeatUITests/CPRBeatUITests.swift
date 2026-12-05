import XCTest

final class CPRBeatUITests: XCTestCase {
    private func pause(_ seconds: Double = 1.0) {
        Thread.sleep(forTimeInterval: seconds)
    }

    @MainActor private func snap(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    @MainActor func testDemoFlow() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        pause(1.5)
        snap("home")

        let picker = app.segmentedControls["modePicker"]
        XCTAssertTrue(picker.waitForExistence(timeout: 5))
        picker.buttons["30:2"].tap()
        pause(1.0)
        snap("mode_30_2")

        let sound = app.buttons["soundButton"]
        sound.tap()
        pause(0.8)
        sound.tap()
        pause(0.8)

        app.buttons["startStopButton"].tap()
        pause(4.0)
        snap("counting")

        // 30:2 模式數到 30 會切到「人工呼吸」畫面，約 16 秒
        let breathing = app.staticTexts["countLabel"]
        let predicate = NSPredicate(format: "label CONTAINS %@", "人工呼吸")
        let appeared = XCTNSPredicateExpectation(predicate: predicate, object: breathing)
        XCTAssertEqual(XCTWaiter().wait(for: [appeared], timeout: 25), .completed)
        pause(0.8)
        snap("breathing")
        pause(1.5)

        app.buttons["startStopButton"].tap()
        pause(1.2)
        snap("stopped")
    }
}
