//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import SwiftData

// Device-local by design (no CloudKit). Recents reflect inherently
// per-device context — what was looked up on iPad isn't necessarily
// "recent" on iPhone — and keeping recents off CloudKit aligns with
// the storage-split epic's iCloud-cost story. See issue #92.
@Model public class RecentFood: Equatable {
  public var fdcId: Int = 0
  public var name: String = ""
  public var category: String?
  public var dataType: String = ""
  public var vitaminKPer100g: Double?
  public var viewedAt: Date = Date.now
  // Added after 1.4. All nil on a food saved before then, until it's reopened.
  public var reportsVitaminK: Bool?
  public var portionGrams: Double?
  public var portionMeasure: String?

  public init(
    fdcId: Int,
    name: String,
    category: String? = nil,
    dataType: String,
    vitaminKPer100g: Double? = nil,
    viewedAt: Date = .now
  ) {
    self.fdcId = fdcId
    self.name = name
    self.category = category
    self.dataType = dataType
    self.vitaminKPer100g = vitaminKPer100g
    self.viewedAt = viewedAt
  }

  public convenience init(from food: FoodItem) {
    self.init(
      fdcId: food.id,
      name: food.name,
      category: food.category,
      dataType: food.dataType,
      viewedAt: .now
    )
    updateVitaminK(from: food)
  }

  public func updateVitaminK(from food: FoodItem) {
    let portion = food.defaultPortion
    vitaminKPer100g = Self.vitaminKPer100g(from: food.nutrients)
    reportsVitaminK = food.reportsVitaminK
    portionGrams = portion?.gramWeight
    portionMeasure = portion?.measure
  }

  // FDC nutrient numbers 428/429/430 are the vitamin K family
  // (menaquinone-4, dihydrophylloquinone, phylloquinone). Values
  // are reported per 100 g, so summing matches the cache contract.
  public static func vitaminKPer100g(from nutrients: [FoodNutrient]?) -> Double? {
    guard let nutrients else { return nil }
    let sum = nutrients
      .filter(\.isVitaminK)
      .reduce(0.0) { $0 + $1.value }
    return sum > 0 ? sum : nil
  }
}

#if DEBUG
  extension RecentFood {
    nonisolated(unsafe) public static let samples = [
      RecentFood(
        fdcId: 2_341_130,
        name: "Cheese, Muenster, reduced fat",
        category: "Cheese",
        dataType: "Survey (FNDDS)",
        vitaminKPer100g: 1.5
      ),
      RecentFood(
        fdcId: 2_345_430,
        name: "Fennel bulb, cooked",
        category: "Other vegetables and combinations",
        dataType: "Survey (FNDDS)",
        vitaminKPer100g: 74.1
      )
    ]
  }
#endif
