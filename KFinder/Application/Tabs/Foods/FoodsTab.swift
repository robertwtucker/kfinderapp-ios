//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import DesignSystem
import OSLog
import SwiftUI

enum SearchScope: String, CaseIterable {
  case fdc = "FoodData Central"
  case favorites = "Favorites"
}

struct FoodsTab: View {
  @Bindable private var helper = FoodSearchHelper()
  @State private var searchScope = SearchScope.fdc

  private let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier!,
    category: String(describing: FoodsTab.self))

  var body: some View {
    NavigationStack {
      // Overlay the list, not the stack, so top-anchored views like
      // LoadingView sit below the search bar instead of on top of it.
      FoodsListView(foods: helper.foods)
        .overlay {
          if helper.isQueryTooShort {
            ContentUnavailableView {
              Label("foods.search.init", systemImage: "magnifyingglass")
            } description: {
              Text("foods.search.description")
            }
          } else if helper.foods.isEmpty {
            if helper.isSearching {
              LoadingView()
            } else if helper.searchFailed {
              ContentUnavailableView {
                Label(
                  "foods.search.error.title",
                  systemImage: "exclamationmark.triangle")
              } description: {
                Text("foods.search.error.description")
              } actions: {
                // Safe outside `.task(id:)`: if the query changes meanwhile,
                // search() discards this retry's result.
                Button("foods.search.retry") {
                  Task {
                    await helper.search()
                    await helper.reportOutcome()
                  }
                }
              }
            } else {
              ContentUnavailableView.search
            }
          }
        }
    }
    .searchable(text: $helper.query, prompt: "foods.search.prompt")
    // TODO: Implement Favorites  //swiftlint:disable:this todo
    //    .searchScopes($searchScope) {
    //      ForEach(SearchScope.allCases, id: \.self) { scope in
    //        Text(scope.rawValue)
    //      }
    //    }
    .autocapitalization(.none)
    .disableAutocorrection(true)
    .task(id: helper.query) {
      await helper.search()
      await helper.reportOutcome()
    }
  }
}
