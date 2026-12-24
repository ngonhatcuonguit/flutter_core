import XCTest

final class StoreUITests: XCTestCase {
  private let app = XCUIApplication()
  private let bank = XCUIApplication(bundleIdentifier: "vn.training.jpbankdemo")

  override func setUp() {
    continueAfterFailure = false
    app.launch()
  }

  private func capture(_ name: String) {
    let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
    shot.name = name
    shot.lifetime = .keepAlways
    add(shot)
  }

  private func checkStoreTitle() {
    let title = app.staticTexts["storeTitle"]
    XCTAssertTrue(title.waitForExistence(timeout: 3))
    XCTAssertEqual(title.label, "App Store Demo")
    XCTAssertFalse(app.staticTexts["DEMO"].exists)
  }

  func testSearchAndCancel() {
    let field = app.textFields["search"]
    XCTAssertTrue(field.waitForExistence(timeout: 5))
    checkStoreTitle()
    capture("home")
    field.tap()
    field.typeText("pay")
    let suggestion = app.buttons["PayPay銀行"]
    XCTAssertTrue(suggestion.waitForExistence(timeout: 3))
    checkStoreTitle()
    capture("suggestions")
    suggestion.tap()
    let detail = app.buttons["bankDetail"]
    XCTAssertTrue(detail.waitForExistence(timeout: 5))
    checkStoreTitle()
    capture("results")
    detail.tap()
    XCTAssertTrue(app.staticTexts["Hướng dẫn"].waitForExistence(timeout: 3))
    checkStoreTitle()
    capture("details")
    app.navigationBars.buttons.firstMatch.tap()
    app.buttons["cancelSearch"].tap()
    XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 3))
  }

  func testConfiguration() {
    app.buttons["settings"].tap()
    app.buttons["resultSettings"].tap()
    app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'group-'")).firstMatch.tap()
    XCTAssertTrue(app.textFields["keywords"].exists || app.textViews["keywords"].exists)
    capture("settings")
    app.buttons["addPhoto"].tap()
    XCTAssertTrue(app.buttons["Cancel"].waitForExistence(timeout: 4) || app.buttons["Hủy"].exists)
    capture("picker")
  }

  // Run the opt-in integration checks on a simulator with the bank app installed.
  func testOpenBank() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["BANK_INSTALLED"] == "1")
    let field = app.textFields["search"]
    field.tap()
    field.typeText("PAYPAY bank\n")
    let open = app.buttons["openBank"]
    XCTAssertTrue(open.waitForExistence(timeout: 4))
    open.tap()
    XCTAssertTrue(bank.wait(for: .runningForeground, timeout: 10))
    capture("bank")
  }

  func testColdShortcut() throws {
    try checkShortcut(cold: true)
  }

  func testWarmShortcut() throws {
    try checkShortcut(cold: false)
  }

  private func checkShortcut(cold: Bool) throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["BANK_INSTALLED"] == "1")
    if cold {
      bank.terminate()
    } else {
      bank.launch()
      XCTAssertTrue(bank.wait(for: .runningForeground, timeout: 8))
      // Let the login screen finish its opening animation.
      sleep(3)
    }
    XCUIDevice.shared.press(.home)
    let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    let icon = home.icons["PayPay銀行 デモ"]
    // Wait for the SpringBoard page transition before querying the icon.
    sleep(1)
    if !icon.isHittable {
      home.swipeRight()
      for _ in 0..<3 {
        if icon.isHittable { break }
        home.swipeLeft()
      }
    }
    capture("springboard")
    XCTAssertTrue(icon.isHittable)
    icon.press(forDuration: 1.2)
    let edit = home.buttons["vn.training.jpbankdemo.edit"]
    XCTAssertTrue(edit.waitForExistence(timeout: 5))
    capture("menu")
    edit.tap()
    XCTAssertTrue(bank.wait(for: .runningForeground, timeout: 10))
    let title = bank.descendants(matching: .any)
      .matching(NSPredicate(format: "label CONTAINS 'デモ設定'")).firstMatch
    XCTAssertTrue(title.waitForExistence(timeout: 15))
    sleep(1)
    capture(cold ? "coldEdit" : "warmEdit")
  }

  func testPhotoPersistence() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["SAMPLE_PHOTO"] == "1")
    app.buttons["settings"].tap()
    app.buttons["resultSettings"].tap()
    app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'group-'")).firstMatch.tap()
    app.buttons["addPhoto"].tap()
    // Scope the lookup to the system picker, above the SwiftUI form.
    let photo = app.images.matching(identifier: "PXGGridLayout-Info").firstMatch
    XCTAssertTrue(photo.waitForExistence(timeout: 8))
    capture("photos")
    // The iOS 26 picker exposes thumbnails as images. The parent grid
    // handles touch events, so tap the actual center of the thumbnail.
    let frame = photo.frame
    app.coordinate(withNormalizedOffset: .zero)
      .withOffset(CGVector(dx: frame.midX, dy: frame.midY)).tap()
    let add = app.buttons.matching(NSPredicate(format: "label IN {'Add','Done','Add (1)'}"))
      .firstMatch
    XCTAssertTrue(add.waitForExistence(timeout: 3))
    add.tap()
    XCTAssertTrue(app.buttons["Đổi ảnh"].waitForExistence(timeout: 6))
    capture("selected")
    app.navigationBars.buttons.firstMatch.tap()
    app.navigationBars.buttons.firstMatch.tap()
    app.buttons["saveSettings"].tap()
    XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 3))
    app.terminate()
    app.launch()
    app.textFields["search"].tap()
    app.textFields["search"].typeText("paypay\n")
    XCTAssertTrue(app.buttons["openBank"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.images["resultImage"].waitForExistence(timeout: 3))
    capture("personalized")
  }
}
