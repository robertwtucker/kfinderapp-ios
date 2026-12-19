//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Testing

@testable import Models

@Suite("Vitamin K")
struct VitaminKTests {

  @Suite("FoodNutrient.isVitaminK")
  struct IsVitaminK {
    @Test("is true for 428")
    func menaquinone() {
      let nutrient = FoodNutrient(
        number: "428", name: "Menaquinone-4", unitName: "UG", value: 5)
      #expect(nutrient.isVitaminK)
    }

    @Test("is true for 429")
    func dihydrophylloquinone() {
      let nutrient = FoodNutrient(
        number: "429", name: "Dihydrophylloquinone", unitName: "UG", value: 3)
      #expect(nutrient.isVitaminK)
    }

    @Test("is true for 430")
    func phylloquinone() {
      let nutrient = FoodNutrient(
        number: "430", name: "Vitamin K", unitName: "UG", value: 74.1)
      #expect(nutrient.isVitaminK)
    }

    @Test("is false for a non-K nutrient")
    func protein() {
      let nutrient = FoodNutrient(
        number: "203", name: "Protein", unitName: "G", value: 24.7)
      #expect(!nutrient.isVitaminK)
    }

    @Test("is false for a number that only contains 430")
    func substringIsNotAMatch() {
      let nutrient = FoodNutrient(
        number: "1430", name: "Not Vitamin K", unitName: "UG", value: 9)
      #expect(!nutrient.isVitaminK)
    }
  }

  @Suite("RecentFood.vitaminKPer100g")
  struct Sum {
    @Test("sums 428 and 430")
    func sumsMultipleForms() {
      let nutrients = [
        FoodNutrient(
          number: "428", name: "Menaquinone-4", unitName: "UG", value: 5),
        FoodNutrient(
          number: "430", name: "Vitamin K", unitName: "UG", value: 74.1),
        FoodNutrient(
          number: "203", name: "Protein", unitName: "G", value: 24.7)
      ]
      let sum = RecentFood.vitaminKPer100g(from: nutrients)
      #expect(sum != nil)
      #expect(abs((sum ?? 0) - 79.1) < 0.001)
    }

    @Test("returns the single form when only one is present")
    func singleForm() {
      let nutrients = [
        FoodNutrient(
          number: "429", name: "Dihydrophylloquinone", unitName: "UG", value: 3)
      ]
      #expect(RecentFood.vitaminKPer100g(from: nutrients) == 3)
    }

    @Test("returns nil when nutrients is nil")
    func nilNutrients() {
      #expect(RecentFood.vitaminKPer100g(from: nil) == nil)
    }

    @Test("returns nil when no Vitamin K nutrients are present")
    func none() {
      let nutrients = [
        FoodNutrient(
          number: "203", name: "Protein", unitName: "G", value: 24.7)
      ]
      #expect(RecentFood.vitaminKPer100g(from: nutrients) == nil)
    }

    @Test("returns nil when every Vitamin K value is zero")
    func zeroValues() {
      let nutrients = [
        FoodNutrient(
          number: "430", name: "Vitamin K", unitName: "UG", value: 0)
      ]
      #expect(RecentFood.vitaminKPer100g(from: nutrients) == nil)
    }

    @Test("ignores a number that only contains 430")
    func ignoresSubstring() {
      let nutrients = [
        FoodNutrient(
          number: "1430", name: "Not Vitamin K", unitName: "UG", value: 9),
        FoodNutrient(
          number: "430", name: "Vitamin K", unitName: "UG", value: 2)
      ]
      #expect(RecentFood.vitaminKPer100g(from: nutrients) == 2)
    }
  }
}
