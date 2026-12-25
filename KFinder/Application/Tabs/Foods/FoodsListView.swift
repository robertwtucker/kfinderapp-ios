//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Models
import Services
import SwiftUI

struct FoodsListView: View {
  var foods: [FoodItem]

  var body: some View {
    List(foods, id: \.self) { food in
      NavigationLink(value: food) {
        FoodRowView(
          name: food.name, category: food.category,
          serving: food.vitaminKServing)
      }
    }
    .navigationDestination(for: FoodItem.self) { food in
      FoodDetailView(food: food, source: .search)
    }
  }
}

#if DEBUG
#Preview {
  FoodsListView(foods: FoodItem.samples)
    .environment(UserPreferences.shared)
    .modelContainer(previewContainer)
}
#endif
