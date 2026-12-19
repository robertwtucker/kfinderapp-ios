//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models
import Testing

@testable import KFinder

@Suite("FoodDisplayHelper Vitamin K exact match")
struct FoodDisplayHelperVitaminKTests {

  @Test("excludes a number that only contains 430")
  func excludesSubstringMatch() {
    let food = FoodItem(
      id: 1, name: "Test", dataType: "Survey",
      nutrients: [
        FoodNutrient(
          number: "1430", name: "Not Vitamin K",
          unitName: "UG", value: 9.0),
        FoodNutrient(
          number: "430", name: "Vitamin K",
          unitName: "UG", value: 2.0)
      ])
    let helper = FoodDisplayHelper(food)
    #expect(helper.nutrientsWithVitaminK.count == 1)
    #expect(helper.nutrientsWithVitaminK[0].number == "430")
    #expect(helper.nutrientsOtherThanVitaminK.map(\.number) == ["1430"])
  }

  @Test("sum ignores a number that only contains 430")
  func sumIgnoresSubstring() {
    let food = FoodItem(
      id: 1, name: "Test", dataType: "Survey",
      nutrients: [
        FoodNutrient(
          number: "1430", name: "Not Vitamin K",
          unitName: "UG", value: 9.0),
        FoodNutrient(
          number: "430", name: "Vitamin K",
          unitName: "UG", value: 2.0)
      ])
    let helper = FoodDisplayHelper(food)
    #expect(helper.sumOfVitaminKValues == 2.0)
  }
}
