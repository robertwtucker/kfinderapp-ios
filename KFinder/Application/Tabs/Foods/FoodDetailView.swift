//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Models
import OSLog
import Services
import SwiftData
import SwiftUI

struct FoodDetailView: View {
  @Environment(\.modelContext) private var context
  @Query private var recents: [RecentFood]
  @State var food: FoodItem
  @State private var hasReportedOpen = false

  private let source: AnalyticsEvent.FoodSource

  private let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier!,
    category: String(describing: FoodDetailView.self))

  init(food: FoodItem, source: AnalyticsEvent.FoodSource) {
    self.food = food
    self.source = source
    let fdcId = food.id
    _recents = Query(filter: #Predicate<RecentFood> { $0.fdcId == fdcId })
  }

  var body: some View {
    let helper = FoodDisplayHelper(food)

    // The header is a row of the list so that it scrolls. Pinned above the
    // list, it cut off its text at large accessibility sizes.
    List {
      Section {
        VStack(alignment: .leading, spacing: .foodComponentPadding) {
          Text(food.name)
            .font(.title)
          Text(helper.category)
            .font(.headline)
          Text(helper.extra)
            .font(.callout)
          Text(food.vitaminKServing.summary)
            .font(.headline)
          Text(helper.citation)
            .font(.footnote)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Lines up with the section headings. Closer to the edge, the row's
        // rounded corner clips the last line on iOS 27.
        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
        .listRowBackground(Color.clear)
      }
      FoodNutrientSections(food: food)
    }
    .onAppear {
      // Switching tabs and back runs this again for the same open.
      if !hasReportedOpen {
        hasReportedOpen = true
        Analytics.send(.foodOpened(source))
      }
      if let stored = recents.first {
        logger.debug("Updating recent food: '[\(food.id)]  \(food.name)'")
        stored.viewedAt = .now
        stored.updateVitaminK(from: food)
      } else {
        logger.debug("Storing new recent food: '[\(food.id)]  \(food.name)'")
        context.insert(RecentFood(from: food))
      }
      try? context.save()
      // Write-time prune — bounds the store, not the fetch (#95).
      UserPreferences.shared.enforceRecentFoodsLimit()
    }
  }
}

#if DEBUG
#Preview {
  FoodDetailView(food: FoodItem.samples[1], source: .search)
}
#endif
