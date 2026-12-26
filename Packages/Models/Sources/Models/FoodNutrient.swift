//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import SwiftData

@Model public class FoodNutrient {
  public var number: String = ""
  public var name: String = ""
  public var unitName: String = ""
  public var value: Double = 0
  // Optional FoodItem to auto-create inverse relationship
  public var food: FoodItem?

  public init(
    number: String, name: String, unitName: String, value: Double,
    food: FoodItem? = nil
  ) {
    self.number = number
    self.name = name
    self.unitName = unitName
    self.value = value
    self.food = food
  }

  public init(from: SearchFoodNutrient, food: FoodItem? = nil) {
    self.number = from.number
    self.name = from.name
    self.unitName = from.unitName
    self.value = from.value
    self.food = food
  }

  // FDC nutrient numbers 428/429/430 are the vitamin K family
  // (menaquinone-4, dihydrophylloquinone, phylloquinone).
  public var isVitaminK: Bool {
    ["428", "429", "430"].contains(number)
  }

  public var unitOfMeasure: String {
    switch unitName.lowercased() {
    case "kj":
      return "kJ"
    case "ug":
      return "µg"
    case "µg":
      return "µg"
    default:
      return unitName.lowercased()
    }
  }

  /// FoodData Central reports `value` per 100 g. This is the amount in `grams`
  /// of the food, rounded the way it's shown.
  public func amount(forGrams grams: Double) -> Double {
    Self.rounded(value * grams / 100)
  }

  // One decimal place below 10, none above.
  static func rounded(_ amount: Double) -> Double {
    amount < 10 ? (amount * 10).rounded() / 10 : amount.rounded()
  }
}
