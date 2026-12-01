import XCTest

@MainActor
internal final class GridlyFlowTests: XCTestCase {
  internal override func setUpWithError() throws {
    continueAfterFailure = false
  }

  internal func testImportCropMeasureCopyAndRecrop() throws {
    let app = XCUIApplication()
    app.launch()
    capture("01-paper")
    reveal(app.buttons["choosePhoto"], in: app)
    app.buttons["choosePhoto"].tap()
    let photo = app.images.matching(NSPredicate(format: "label BEGINSWITH 'Photo'")).firstMatch
    XCTAssertTrue(photo.waitForExistence(timeout: 10), app.debugDescription)
    photo.tap()
    XCTAssertTrue(app.buttons["confirmCrop"].waitForExistence(timeout: 15))
    capture("02-crop")
    app.buttons["confirmCrop"].tap()

    let canvas = app.otherElements["measurementCanvas"]
    XCTAssertTrue(canvas.waitForExistence(timeout: 10))
    canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.5)).tap()
    canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.5)).tap()
    let result = app.staticTexts["measurementDistance"]
    XCTAssertTrue(result.waitForExistence(timeout: 5))
    let originalResult = result.label
    capture("03-measure")
    let numericResult = originalResult
      .replacingOccurrences(of: ",", with: ".")
      .filter { "0123456789.".contains($0) }
    let distance = try XCTUnwrap(Double(numericResult), result.debugDescription)
    XCTAssertEqual(distance, 105, accuracy: 1)

    canvas.pinch(withScale: 2, velocity: 1)
    XCTAssertEqual(result.label, originalResult)
    app.buttons["Fit paper to screen"].tap()
    XCTAssertEqual(result.label, originalResult)

    let copy = app.buttons["copyMeasurement"]
    reveal(copy, in: app)
    copy.tap()
    XCTAssertEqual(copy.label, "Copied")
    capture("04-result")
    let grid = app.buttons["8 × 8"]
    reveal(grid, in: app)
    grid.tap()
    XCTAssertTrue((canvas.value as? String)?.contains("8 × 8") == true)
    let opacity = app.sliders["Photo opacity"]
    reveal(opacity, in: app)
    opacity.adjust(toNormalizedSliderPosition: 0.2)
    XCTAssertEqual(result.label, originalResult)
    opacity.adjust(toNormalizedSliderPosition: 1)

    rotate(to: .landscapeLeft, in: app)
    XCTAssertEqual(result.label, originalResult)
    capture("04-landscape")
    rotate(to: .portrait, in: app)

    app.buttons["Crop"].tap()
    XCTAssertTrue(app.buttons["confirmCrop"].waitForExistence(timeout: 5))
    app.buttons["Cancel"].tap()
    XCTAssertEqual(result.label, originalResult)

    app.buttons["Crop"].tap()
    app.buttons["confirmCrop"].tap()
    XCTAssertFalse(result.exists)
    capture("05-recrop-clears-measurement")
    app.navigationBars.buttons["Gridly"].tap()
    reveal(app.buttons["choosePhoto"], in: app)
    XCTAssertTrue(app.buttons["choosePhoto"].waitForExistence(timeout: 5))
  }

  internal func testCustomPaperValidation() {
    let app = XCUIApplication()
    app.launch()
    app.buttons["paperPreset"].tap()
    app.buttons["Custom"].tap()
    let width = app.textFields["customWidth"]
    XCTAssertTrue(width.waitForExistence(timeout: 5))
    width.tap()
    width.press(forDuration: 1.2)
    if app.menuItems["Select All"].waitForExistence(timeout: 2) {
      app.menuItems["Select All"].tap()
    } else {
      width.tap(withNumberOfTaps: 3, numberOfTouches: 1)
    }
    width.typeText("0")
    app.buttons["Done"].tap()
    capture("06-invalid-paper")
    XCTAssertFalse(app.buttons["choosePhoto"].isEnabled)
  }

  private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
    for _ in 0..<5 {
      if element.isHittable { return }
      app.swipeUp()
    }
  }

  private func rotate(to orientation: UIDeviceOrientation, in app: XCUIApplication) {
    XCUIDevice.shared.orientation = orientation
    let window = app.windows.firstMatch
    let isLandscape = orientation == .landscapeLeft
    let settled = XCTNSPredicateExpectation(
      predicate: NSPredicate { _, _ in
        let frame = window.frame
        return isLandscape ? frame.width > frame.height : frame.height > frame.width
      },
      object: nil
    )
    XCTAssertEqual(XCTWaiter.wait(for: [settled], timeout: 5), .completed)
  }

  private func capture(_ name: String) {
    let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }
}
