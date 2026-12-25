//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Testing

@testable import Models

@Suite("VitaminKServing")
struct VitaminKServingTests {
  private func makeFood(
    vitaminK: Double?, measures: [FoodMeasure] = []
  ) -> FoodItem {
    FoodItem(
      id: 1, name: "Test", dataType: "Survey",
      nutrients: vitaminK.map {
        [FoodNutrient(
          number: "430", name: "Vitamin K", unitName: "UG", value: $0)]
      } ?? [],
      measures: measures)
  }

  // A 100 g portion makes the per 100 g amount the portion's amount.
  @Test(
    "levels follow the FDA guide, using the number as shown",
    arguments: [
      (0.01, .low), (6, .low), (6.04, .low), (6.1, .medium), (23.4, .medium),
      (23.6, .high), (24, .high), (500, .high)
    ] as [(Double, VitaminKServing.Level)])
  func levels(amount: Double, level: VitaminKServing.Level) {
    let serving = VitaminKServing(per100g: amount, portionGrams: 100)
    #expect(serving.level == level)
  }

  @Test("scales the amount to the portion")
  func scales() {
    let serving = VitaminKServing(per100g: 74.1, portionGrams: 78)
    #expect(serving.micrograms == 58)
    #expect(abs(serving.share(ofTarget: 116) - 0.5) < 0.001)
    #expect(serving.share(ofTarget: 0) == 0)
  }

  @Test("tells zero, trace, and missing amounts apart")
  func zeroTraceMissing() {
    let zero = VitaminKServing(per100g: 0, portionGrams: 50)
    #expect(zero.micrograms == 0 && !zero.isTrace && zero.level == nil)

    let trace = VitaminKServing(per100g: 0.02, portionGrams: 50)
    #expect(trace.isTrace && trace.level == .low)

    let missing = VitaminKServing(per100g: nil, portionGrams: 50)
    #expect(missing.micrograms == nil && !missing.isTrace)
    #expect(missing.level == nil)
  }

  @Test("uses 100 g and no level without a portion", arguments: [nil, 0.0])
  func noPortion(grams: Double?) {
    let serving = VitaminKServing(
      per100g: 300, portionGrams: grams, measure: "1 cup")
    #expect(serving.gramWeight == 100)
    #expect(serving.micrograms == 300)
    #expect(serving.measure == nil)
    #expect(serving.level == nil)
  }

  @Test("names the default portion by the first measure of the same weight")
  func namesPortion() {
    let food = makeFood(
      vitaminK: 1.5,
      measures: [
        FoodMeasure(id: 1, text: "Quantity not specified", gramWeight: 21, rank: 5),
        FoodMeasure(id: 2, text: "1 thin slice", gramWeight: 21, rank: 3),
        FoodMeasure(id: 3, text: "1 slice", gramWeight: 21, rank: 2),
        FoodMeasure(id: 4, text: "1 cup", gramWeight: 113, rank: 1)
      ])
    #expect(food.vitaminKServing.gramWeight == 21)
    #expect(food.vitaminKServing.measure == "1 slice")
  }

  @Test("has no default portion when USDA lists none")
  func noDefaultPortion() {
    let food = makeFood(
      vitaminK: 10,
      measures: [FoodMeasure(id: 1, text: "1 cup", gramWeight: 113, rank: 1)])
    #expect(food.defaultPortion == nil)
    #expect(food.vitaminKServing.gramWeight == 100)
  }

  @Test("a food without a Vitamin K nutrient is missing data, not zero")
  func missingNutrient() {
    #expect(makeFood(vitaminK: nil).vitaminKServing.micrograms == nil)
    #expect(makeFood(vitaminK: 0).vitaminKServing.micrograms == 0)
  }

  @Test("a recent food shows the same as the food it came from")
  func recentMatchesFood() {
    let portion = FoodMeasure(
      id: 1, text: "Quantity not specified", gramWeight: 13, rank: 1)
    for amount in [nil, 0, 390] as [Double?] {
      let food = makeFood(vitaminK: amount, measures: [portion])
      #expect(RecentFood(from: food).vitaminKServing == food.vitaminKServing)
    }
  }

  @Test("a recent food saved before portions shows its amount per 100 g")
  func olderRecent() {
    let older = RecentFood(
      fdcId: 1, name: "Test", dataType: "Survey", vitaminKPer100g: 74.1)
    #expect(older.vitaminKServing?.micrograms == 74)
    #expect(older.vitaminKServing?.level == nil)

    // Zero used to mean both "none" and "not reported".
    older.vitaminKPer100g = 0
    #expect(older.vitaminKServing == nil)
  }
}
