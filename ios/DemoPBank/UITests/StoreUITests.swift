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
    XCTAssertEqual(title.label, "🟠 App Store")
    let oldLabel = NSPredicate(format: "label CONTAINS[c] 'demo' OR label CONTAINS 'デモ'")
    XCTAssertFalse(app.descendants(matching: .any).matching(oldLabel).firstMatch.exists)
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
    XCTAssertTrue(detail.label.contains("PayPay銀行"))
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
    capture("configuration")
    settings.tap()
    let group = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'group-'"))
      .firstMatch
    XCTAssertTrue(group.waitForExistence(timeout: 4))
    capture("groups")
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
    let keywords = app.descendants(matching: .any)["keywords"]
    XCTAssertTrue(keywords.exists)
    let value = keywords.value as? String ?? ""
    XCTAssertTrue(value.contains("PayPay"))
    XCTAssertFalse(value.contains("デモ"))
    capture("settings")
    showPhotoPicker("addPhoto")
    XCTAssertTrue(app.buttons["Cancel"].waitForExistence(timeout: 4) || app.buttons["Hủy"].exists)
    capture("picker")
  }

  func testMissingBank() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["BANK_INSTALLED"] == "0")
    let field = app.textFields["search"]
    field.tap()
    field.typeText("PayPay\n")
    let open = app.buttons["openBank"]
    XCTAssertTrue(open.waitForExistence(timeout: 5))
    open.tap()
    let alert = app.alerts["Không mở được ứng dụng luyện tập"]
    XCTAssertTrue(alert.waitForExistence(timeout: 5))
    XCTAssertTrue(
      alert.staticTexts[
        "Hãy kiểm tra xem ứng dụng luyện tập PayPay銀行 đã được cài trên iPhone này chưa."
      ]
      .exists)
    capture("missingBank")
    alert.buttons["Đóng"].tap()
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
    capture("photoGrid")
    let frame = photo.frame
    app.coordinate(withNormalizedOffset: .zero)
      .withOffset(CGVector(dx: frame.midX, dy: frame.midY)).tap()
  }

  private func confirmCrop() {
    let preview = app.buttons["previewCrop"]
    XCTAssertTrue(preview.waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["saveCrop"].exists)
    preview.tap()
    let save = app.buttons["saveCrop"]
    XCTAssertTrue(save.waitForExistence(timeout: 6))
    save.tap()
    XCTAssertTrue(save.waitForNonExistence(timeout: 8))
  }

  private func startGuidedImport() {
    app.buttons["settings"].tap()
    let button = app.buttons["frameGuide"]
    XCTAssertTrue(button.waitForExistence(timeout: 5))
    button.tap()
    XCTAssertTrue(app.buttons["guideLibrary"].waitForExistence(timeout: 5))
    capture("frameGuide")
    app.buttons["guideLibrary"].tap()
    choosePhoto(index: Int(ProcessInfo.processInfo.environment["STORE_HOME_INDEX"] ?? "0") ?? 0)
    XCTAssertTrue(app.buttons["saveCrop"].waitForExistence(timeout: 20))
    capture("guidedPreview")
  }

  func testGuidedCancel() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["STORE_SCREENSHOT"] == "1")
    XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 5))
    let existing = app.images["recommendedImage"].waitForExistence(timeout: 2)
    let height = existing ? app.images["recommendedImage"].frame.height : 0
    startGuidedImport()
    app.buttons["alignCrop"].tap()
    let zoom = app.sliders["frameZoom"]
    XCTAssertTrue(zoom.waitForExistence(timeout: 4))
    XCTAssertFalse(app.buttons["saveCrop"].isEnabled)
    XCTAssertTrue(app.buttons["fitFrame"].exists)
    app.buttons["fitFrame"].tap()
    zoom.adjust(toNormalizedSliderPosition: 0.2)
    let photo = app.otherElements["recommendedImage"]
    XCTAssertTrue(photo.waitForExistence(timeout: 4))
    photo.swipeRight()
    app.buttons["Đặt lại"].tap()
    capture("alignment")
    app.buttons["finishAlignment"].tap()
    XCTAssertTrue(app.buttons["cancelPreview"].waitForExistence(timeout: 4))
    capture("guidedAligned")
    app.buttons["cancelPreview"].tap()
    XCTAssertTrue(app.buttons["guideLibrary"].waitForExistence(timeout: 5))
    app.terminate()
    app.launch()
    XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 5))
    XCTAssertEqual(app.images["recommendedImage"].waitForExistence(timeout: 2), existing)
    if existing { XCTAssertEqual(app.images["recommendedImage"].frame.height, height, accuracy: 1) }
  }

  func testGuidedPayPay() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["STORE_RESULT"] == "1")
    app.buttons["settings"].tap()
    app.buttons["frameGuide"].tap()
    let picker = app.buttons["frameSlot"]
    XCTAssertTrue(picker.waitForExistence(timeout: 5))
    picker.tap()
    app.buttons["Ảnh xem trước PayPay"].tap()
    XCTAssertTrue(app.descendants(matching: .any)["guideBankRow"].waitForExistence(timeout: 4))
    capture("payPayGuide")
    app.buttons["guideLibrary"].tap()
    choosePhoto(index: Int(ProcessInfo.processInfo.environment["STORE_RESULT_INDEX"] ?? "0") ?? 0)
    XCTAssertTrue(app.buttons["saveCrop"].waitForExistence(timeout: 20))
    XCTAssertTrue(app.descendants(matching: .any)["previewBankRow"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["openBank"].exists)
    capture("payPayPreview")
    app.buttons["saveCrop"].tap()
    XCTAssertTrue(app.buttons["payPayImage"].waitForExistence(timeout: 8))
    XCTAssertTrue(app.buttons["cancelSearch"].exists)
    XCTAssertEqual(app.buttons.matching(identifier: "openBank").count, 1)
  }

  func testGuidedSave() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["STORE_SCREENSHOT"] == "1")
    let hadCategories = app.images["categoryImage"].waitForExistence(timeout: 1.5)
    startGuidedImport()
    app.buttons["saveCrop"].tap()
    XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 8))
    XCTAssertEqual(app.images.matching(identifier: "recommendedImage").count, 1)
    // The 428 pt source may come from another phone or a downsampled copy.
    let frame = app.images["recommendedImage"].frame
    XCTAssertEqual(frame.width, app.frame.width - 40, accuracy: 1)
    XCTAssertEqual(frame.height, frame.width * 218 / 388, accuracy: 3)
    XCTAssertEqual(app.images["categoryImage"].exists, hadCategories)
    capture("guidedSaved")
    app.terminate()
    app.launch()
    XCTAssertTrue(app.images["recommendedImage"].waitForExistence(timeout: 6))
  }

  // Supply a search result screenshot with a PayPay row first in Photos.
  func testPayPayImport() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["STORE_RESULT"] == "1")
    openResultGroup()
    showPhotoPicker("add-payPay")
    choosePhoto(index: Int(ProcessInfo.processInfo.environment["STORE_RESULT_INDEX"] ?? "0") ?? 0)
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 20))
    XCTAssertTrue(
      app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Đã tìm thấy PayPay'"))
        .firstMatch.exists)
    if app.buttons["Thay cả vùng"].exists { app.buttons["Thay cả vùng"].tap() }
    capture("payPayCrop")
    confirmCrop()
    // One confirmation must take us straight to the interactive result screen.
    XCTAssertTrue(app.buttons["cancelSearch"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["saveSettings"].exists)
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
    XCTAssertFalse(app.buttons["saveCrop"].exists)
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 12))
    capture("crop")
    XCTAssertTrue(app.switches["pairHome"].exists)
    XCTAssertEqual(app.switches["pairHome"].value as? String, "1")
    let original = app.staticTexts["cropSize"].label
    app.buttons["Tăng 1 pixel"].tap()
    XCTAssertNotEqual(original, app.staticTexts["cropSize"].label)
    app.buttons["Giảm 1 pixel"].tap()
    XCTAssertEqual(original, app.staticTexts["cropSize"].label)
    app.buttons["previewCrop"].tap()
    XCTAssertTrue(app.images["recommendedImage"].waitForExistence(timeout: 5))
    XCTAssertTrue(app.images["categoryImage"].waitForExistence(timeout: 5))
    capture("preview")
    app.buttons["editCrop"].tap()
    confirmCrop()
    XCTAssertTrue(app.buttons["settings"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["saveSettings"].exists)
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
    capture("homeSettings")
    app.buttons["recrop-recommended"].firstMatch.tap()
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 8))
    XCTAssertEqual(original, app.staticTexts["cropSize"].label)
    app.buttons["cancelCrop"].tap()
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

  func testApplyKeepsUnrelatedDraft() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["STORE_SCREENSHOT"] == "1")
    app.buttons["settings"].tap()
    XCTAssertTrue(app.buttons["homeSettings"].waitForExistence(timeout: 4))
    app.buttons["homeSettings"].tap()
    let increase = app.buttons["Increment"].firstMatch
    if !increase.waitForExistence(timeout: 2) { app.swipeUp() }
    increase.tap()
    app.navigationBars.buttons.firstMatch.tap()
    XCTAssertTrue(app.staticTexts["pendingSettings"].waitForExistence(timeout: 4))
    app.buttons["importScreenshot"].tap()
    choosePhoto(index: Int(ProcessInfo.processInfo.environment["STORE_HOME_INDEX"] ?? "0") ?? 0)
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 15))
    confirmCrop()
    XCTAssertTrue(app.images["recommendedImage"].waitForExistence(timeout: 5))
    app.buttons["settings"].tap()
    XCTAssertTrue(app.staticTexts["pendingSettings"].waitForExistence(timeout: 4))
    capture("pending")
    app.buttons["cancelSettings"].tap()
    XCTAssertTrue(app.images["categoryImage"].waitForExistence(timeout: 5))
    app.terminate()
    app.launch()
    XCTAssertTrue(app.images["recommendedImage"].waitForExistence(timeout: 5))
    app.buttons["settings"].tap()
    XCTAssertTrue(app.buttons["homeSettings"].waitForExistence(timeout: 4))
    XCTAssertFalse(app.staticTexts["pendingSettings"].exists)
    app.buttons["homeSettings"].tap()
    if !app.buttons["Increment"].firstMatch.waitForExistence(timeout: 2) { app.swipeUp() }
    let stepper = app.buttons["Increment"].firstMatch
    XCTAssertTrue(stepper.waitForExistence(timeout: 4))
    XCTAssertTrue(stepper.label.contains("320 ms"), stepper.label)
  }

  func testImmediateDetail() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["STORE_RESULT"] == "1")
    app.buttons["settings"].tap()
    let detail = app.buttons["detailSettings"]
    XCTAssertTrue(detail.waitForExistence(timeout: 4))
    detail.tap()
    XCTAssertTrue(app.buttons["add-detail"].waitForExistence(timeout: 4))
    capture("detailSettings")
    app.buttons["add-detail"].tap()
    choosePhoto(index: Int(ProcessInfo.processInfo.environment["STORE_RESULT_INDEX"] ?? "0") ?? 0)
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 20))
    confirmCrop()
    XCTAssertTrue(app.images["detailImage"].waitForExistence(timeout: 6))
    XCTAssertTrue(app.buttons["openBank"].exists)
    XCTAssertFalse(app.buttons["saveSettings"].exists)
    capture("detailApplied")
  }

  func testPhotoPersistence() throws {
    try XCTSkipUnless(ProcessInfo.processInfo.environment["SAMPLE_PHOTO"] == "1")
    openResultGroup()
    showPhotoPicker("addPhoto")
    choosePhoto(index: Int(ProcessInfo.processInfo.environment["STORE_RESULT_INDEX"] ?? "0") ?? 0)
    let add = app.buttons.matching(NSPredicate(format: "label IN {'Add','Done','Add (1)'}"))
      .firstMatch
    XCTAssertTrue(add.waitForExistence(timeout: 3))
    add.tap()
    XCTAssertTrue(app.staticTexts["cropSize"].waitForExistence(timeout: 12))
    let foundPayPay = app.staticTexts.matching(
      NSPredicate(format: "label BEGINSWITH 'Đã tìm thấy PayPay'")
    ).firstMatch.exists
    confirmCrop()
    XCTAssertTrue(app.buttons["openBank"].waitForExistence(timeout: 5))
    XCTAssertFalse(app.buttons["saveSettings"].exists)
    capture("selected")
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
