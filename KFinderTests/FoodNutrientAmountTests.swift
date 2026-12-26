//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Models
import Testing

@testable import KFinder

@Suite("FoodNutrient.amountText")
struct FoodNutrientAmountTests {
  private func vitaminK(_ per100g: Double) -> FoodNutrient {
    FoodNutrient(
      number: "430", name: "Vitamin K", unitName: "UG", value: per100g)
  }

  @Test("shows the same amount as the summary for the same portion")
  func matchesSummary() {
    let chard = VitaminKServing(per100g: 866, portionGrams: 75)
    #expect(chard.summary == "High · 650 µg per 75 g")
    #expect(vitaminK(866).amountText(forGrams: chard.gramWeight) == "650 µg")

    let pepper = VitaminKServing(per100g: 7.4, portionGrams: 20)
    #expect(pepper.summary == "Low · 1.5 µg per 20 g")
    #expect(vitaminK(7.4).amountText(forGrams: pepper.gramWeight) == "1.5 µg")
  }

  @Test("doesn't show a tiny amount as zero")
  func tiny() {
    #expect(vitaminK(0.02).amountText(forGrams: 50) == "under 0.1 µg")
    #expect(vitaminK(0).amountText(forGrams: 50) == "0 µg")
  }

  @Test("names the portion the amounts are for")
  func portion() {
    let slice = VitaminKServing(
      per100g: nil, portionGrams: 21, measure: "1 slice")
    #expect(slice.portion == "1 slice (21 g)")
    #expect(VitaminKServing(per100g: 7, portionGrams: nil).portion == "100 g")
  }
}
