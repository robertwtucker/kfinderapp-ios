//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Models
import SwiftUI

struct FoodNutrientListView: View {
  let food: FoodItem

  var body: some View {
    let displayHelper = FoodDisplayHelper(food)
    let serving = food.vitaminKServing

    List {
      Section {
        let kNutrients = displayHelper.nutrientsWithVitaminK
        if kNutrients.isEmpty {
          Text("foods.nutrient.none")
        } else {
          ForEach(kNutrients) { kNutrient in
            foodNutrientRow(kNutrient, grams: serving.gramWeight)
          }
        }
      } header: {
        Text("foods.nutrient.k")
      } footer: {
        Text("foods.vitamink.source")
      }
      Section("foods.nutrient.other \(serving.portion)") {
        let otherNutrients = displayHelper.nutrientsOtherThanVitaminK
        if otherNutrients.isEmpty {
          Text("foods.nutrient.none")
        } else {
          ForEach(otherNutrients) { otherNutrient in
            foodNutrientRow(otherNutrient, grams: serving.gramWeight)
          }
        }
      }
    }
  }

  private func foodNutrientRow(
    _ nutrient: FoodNutrient, grams: Double
  ) -> some View {
    HStack {
      Text(nutrient.name)
      Spacer()
      Text(nutrient.amountText(forGrams: grams))
    }
  }
}
