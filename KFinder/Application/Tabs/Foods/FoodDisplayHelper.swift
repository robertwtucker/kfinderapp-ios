//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models

@Observable class FoodDisplayHelper {
  let food: FoodItem

  init(_ food: FoodItem) {
    self.food = food
  }

  public var category: String {
    return food.category?.capitalized ?? ""
  }

  public var extra: String {
    return food.extra?.capitalized ?? ""
  }

  public var citation: String {
    guard let publicationDate = food.publishedOn else {
      return "\(food.dataType)/\(food.id)"
    }

    let dateFormatter = DateFormatter()
    dateFormatter.dateFormat = "yyyy-MM-dd"
    return
      "\(food.dataType)/\(food.id)/Pub:\(dateFormatter.string(from: publicationDate))"
  }

  public func vitaminKAsPercent(of target: Int) -> Double {
    if sumOfVitaminKValues > 0 {
      return sumOfVitaminKValues / Double(target)
    } else {
      return 0
    }
  }

  public var nutrientsWithVitaminK: [FoodNutrient] {
    food.nutrients?.filter(\.isVitaminK) ?? []
  }

  public var nutrientsOtherThanVitaminK: [FoodNutrient] {
    food.nutrients?.filter { !$0.isVitaminK } ?? []
  }

  public var sumOfVitaminKValues: Double {
    RecentFood.vitaminKPer100g(from: food.nutrients) ?? 0
  }
}
