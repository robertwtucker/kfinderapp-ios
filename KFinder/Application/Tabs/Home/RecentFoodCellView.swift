//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Models
import Services
import SwiftUI

struct RecentFoodCellView: View {
  let food: RecentFood

  var body: some View {
    FoodRowView(
      name: food.name, category: food.category, serving: food.vitaminKServing)
  }
}

#if DEBUG
  #Preview {
    RecentFoodCellView(food: RecentFood.samples[1])
      .environment(UserPreferences.shared)
  }
#endif
