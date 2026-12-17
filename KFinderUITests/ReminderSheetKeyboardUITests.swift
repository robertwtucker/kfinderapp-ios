//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import XCTest

/// Regression test for #142: the keyboard pushed the top of the add and edit
/// reminder sheets, including the title field, off screen.
///
/// Not run in CI (the KFinder scheme skips this target). Before running it,
/// grant Reminders access and start from a fresh install:
///   xcrun simctl privacy <udid> grant reminders dev.eclectic.KFinder
///   xcrun simctl uninstall <udid> dev.eclectic.KFinder
final class ReminderSheetKeyboardUITests: XCTestCase {

  override func setUpWithError() throws {
    continueAfterFailure = false
  }

  @MainActor
  func testTitleFieldStaysOnScreenWithKeyboard() throws {
    let app = XCUIApplication()
    app.launch()

    let enable = app.buttons["Enable"]
    if enable.waitForExistence(timeout: 5) {
      enable.tap()
    }
    let create = app.buttons["Create"]
    XCTAssertTrue(create.waitForExistence(timeout: 10), "Expected a fresh install with Reminders access")
    create.tap()
    try assertHeaderAndFieldVisibleWithKeyboard(in: app, header: "Add Test Reminder")
    app.buttons["Save"].tap()

    let edit = app.buttons["Edit"]
    XCTAssertTrue(edit.waitForExistence(timeout: 10))
    edit.tap()
    try assertHeaderAndFieldVisibleWithKeyboard(in: app, header: "Edit Test Reminder")
  }

  @MainActor
  private func assertHeaderAndFieldVisibleWithKeyboard(
    in app: XCUIApplication,
    header: String
  ) throws {
    let title = app.staticTexts[header]
    XCTAssertTrue(title.waitForExistence(timeout: 5))
    let field = app.textFields.firstMatch
    field.tap()
    XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))

    let screen = app.windows.firstMatch.frame
    let keyboardTop = app.keyboards.firstMatch.frame.minY
    for element in [title, field] {
      let frame = element.frame
      XCTAssertGreaterThanOrEqual(frame.minY, screen.minY, "\(header): \(element) is above the screen")
      XCTAssertLessThanOrEqual(frame.maxY, keyboardTop, "\(header): \(element) is under the keyboard")
      XCTAssertTrue(element.isHittable, "\(header): \(element) isn't hittable")
    }
  }
}
