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

  private func openResultGroup() {
    app.buttons["settings"].tap()
    let settings = app.buttons["resultSettings"]
    XCTAssertTrue(settings.waitForExistence(timeout: 4))
    settings.tap()
    let group = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'group-'"))
      .firstMatch
    XCTAssertTrue(group.waitForExistence(timeout: 4))
    group.tap()
  }

  private func showPhotoPicker(_ identifier: String) {
    let button = app.buttons[identifier]
    // An existing gallery can push this row below the visible part of the Form.
    for _ in 0..<6 {
      if button.exists && button.isHittable { break }
      app.swipeUp()
    }
    XCTAssertTrue(button.isHittable)
    button.tap()
  }

  func testConfiguration() {
    openResultGroup()
    XCTAssertTrue(app.textFields["keywords"].exists || app.textViews["keywords"].exists)
    capture("settings")
    showPhotoPicker("addPhoto")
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

  private func choosePhoto(index: Int = 0) {
    // iOS exposes thumbnails as images but routes touches to the parent grid.
    let photo = app.images.matching(identifier: "PXGGridLayout-Info").element(boundBy: index)
    XCTAssertTrue(photo.waitForExistence(timeout: 8))
    let frame = photo.frame
    app.coordinate(withNormalizedOffset: .zero)
      .withOffset(CGVector(dx: frame.midX, dy: frame.midY)).tap()
  }

  // Supply a search result screenshot with a PayPay row first in Photos.
  func testPayPayImport() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["STORE_RESULT"] == "1")
    openResultGroup()
    showPhotoPicker("add-payPay")
    choosePhoto()
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 20))
    XCTAssertTrue(
      app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Đã tìm thấy PayPay'"))
        .firstMatch.exists)
    if app.buttons["Thay cả vùng"].exists { app.buttons["Thay cả vùng"].tap() }
    capture("payPayCrop")
    app.buttons["applyCrop"].tap()
    XCTAssertTrue(app.buttons["recrop-payPay"].firstMatch.waitForExistence(timeout: 5))
    app.navigationBars.buttons.firstMatch.tap()
    app.navigationBars.buttons.firstMatch.tap()
    app.buttons["saveSettings"].tap()
    let field = app.textFields["search"]
    XCTAssertTrue(field.waitForExistence(timeout: 4))
    field.tap()
    field.typeText("PayPay\n")
    XCTAssertTrue(app.buttons["payPayImage"].waitForExistence(timeout: 6))
    XCTAssertEqual(app.buttons.matching(identifier: "openBank").count, 1)
    XCTAssertEqual(app.buttons.matching(identifier: "bankDetail").count, 1)
    capture("payPayResult")
    app.buttons["payPayImage"].tap()
    XCTAssertTrue(app.staticTexts["Hướng dẫn"].waitForExistence(timeout: 4))
    if ProcessInfo.processInfo.environment["BANK_INSTALLED"] == "1" {
      app.navigationBars.buttons.firstMatch.tap()
      app.buttons["openBank"].tap()
      XCTAssertTrue(bank.wait(for: .runningForeground, timeout: 10))
    }
  }

  // Supply the index of the 428 pt search screenshot when testing both fixtures.
  func testSectionImport() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["STORE_SCREENSHOT"] == "1")
    app.buttons["settings"].tap()
    XCTAssertTrue(app.buttons["importScreenshot"].waitForExistence(timeout: 4))
    app.buttons["importScreenshot"].tap()
    let index = Int(ProcessInfo.processInfo.environment["STORE_HOME_INDEX"] ?? "0") ?? 0
    choosePhoto(index: index)
    let apply = app.buttons["applyCrop"]
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 12))
    capture("crop")
    XCTAssertTrue(app.switches["pairHome"].exists)
    XCTAssertEqual(app.switches["pairHome"].value as? String, "1")
    let original = app.staticTexts["cropSize"].label
    app.buttons["Tăng 1 pixel"].tap()
    XCTAssertNotEqual(original, app.staticTexts["cropSize"].label)
    app.buttons["Giảm 1 pixel"].tap()
    XCTAssertEqual(original, app.staticTexts["cropSize"].label)
    app.swipeUp()
    app.buttons["previewCrop"].tap()
    XCTAssertTrue(app.images["recommendedImage"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.images["categoryImage"].waitForExistence(timeout: 5))
    capture("preview")
    app.navigationBars.buttons.firstMatch.tap()
    apply.tap()
    app.buttons["saveSettings"].tap()
    XCTAssertTrue(app.images["recommendedImage"].waitForExistence(timeout: 5))
    app.terminate()
    app.launch()
    XCTAssertTrue(app.images["categoryImage"].waitForExistence(timeout: 6))
    let list = app.images["recommendedImage"]
    XCTAssertEqual(list.frame.minX, 20, accuracy: 1)
    XCTAssertEqual(list.frame.height, 218, accuracy: 3)
    XCTAssertEqual(app.images["categoryImage"].frame.minY, 514, accuracy: 4)
    XCTAssertEqual(app.textFields.matching(identifier: "search").count, 1)
    capture("sections")
    app.buttons["settings"].tap()
    XCTAssertTrue(app.buttons["homeSettings"].waitForExistence(timeout: 4))
    app.buttons["homeSettings"].tap()
    XCTAssertTrue(app.buttons["recrop-recommended"].firstMatch.waitForExistence(timeout: 4))
    app.buttons["recrop-recommended"].firstMatch.tap()
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 8))
    XCTAssertEqual(original, app.staticTexts["cropSize"].label)
    app.buttons["Hủy"].firstMatch.tap()
    let remove = app.buttons["Xóa"].firstMatch
    XCTAssertTrue(remove.waitForExistence(timeout: 4))
    remove.tap()
    app.navigationBars.buttons.firstMatch.tap()
    app.buttons["saveSettings"].tap()
    XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 4))
    app.terminate()
    app.launch()
    // Both regions referenced one PNG. Removing the first must preserve the second.
    XCTAssertTrue(app.images["categoryImage"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.images["recommendedImage"].exists)
  }

  func testPhotoPersistence() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["SAMPLE_PHOTO"] == "1")
    openResultGroup()
    showPhotoPicker("addPhoto")
    choosePhoto()
    let add = app.buttons.matching(NSPredicate(format: "label IN {'Add','Done','Add (1)'}"))
      .firstMatch
    XCTAssertTrue(add.waitForExistence(timeout: 3))
    add.tap()
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 12))
    let foundPayPay = app.staticTexts.matching(
      NSPredicate(format: "label BEGINSWITH 'Đã tìm thấy PayPay'")
    ).firstMatch.exists
    app.buttons["applyCrop"].tap()
    XCTAssertTrue(app.buttons["Đổi ảnh"].firstMatch.waitForExistence(timeout: 6))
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
    if foundPayPay {
      XCTAssertTrue(app.buttons["payPayImage"].waitForExistence(timeout: 3))
      XCTAssertFalse(app.images["resultImage"].exists)
    } else {
      XCTAssertTrue(app.images["resultImage"].waitForExistence(timeout: 3))
    }
    capture("personalized")
  }
}
