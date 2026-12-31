import XCTest

@MainActor
final class PlaybackUITests: XCTestCase {
    func testPlayPauseEndAndReplay() {
        let app = XCUIApplication()
        app.launch()

        let button = app.buttons["playPause"]
        XCTAssertTrue(button.waitForExistence(timeout: 20))
        XCTAssertEqual(button.label, "Lecture")
        capture(app, "01-accueil")

        let time = app.staticTexts["time"]
        let initialTime = time.label
        button.tap()
        wait(for: "label == 'Pause'", on: button)
        XCTAssertFalse(app.staticTexts["error"].exists)
        // Le temps avance seulement si le moteur audio tourne vraiment.
        wait(for: "label != '\(initialTime)'", on: time)
        capture(app, "02-lecture")

        button.tap()
        wait(for: "label == 'Lecture'", on: button)

        // Reprise jusqu'à la fin du son (12 s) : le lecteur doit s'arrêter seul.
        button.tap()
        wait(for: "label == 'Pause'", on: button)
        wait(for: "label == 'Lecture'", on: button, timeout: 25)
        XCTAssertEqual(time.label, initialTime)

        button.tap()
        wait(for: "label == 'Pause'", on: button)
        wait(for: "label != '\(initialTime)'", on: time)
    }

    private func wait(for format: String, on element: XCUIElement, timeout: TimeInterval = 7) {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: format), object: element)
        XCTAssertEqual(XCTWaiter().wait(for: [expectation], timeout: timeout), .completed, format)
    }

    private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
