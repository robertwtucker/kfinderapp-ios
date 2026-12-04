//
// SPDX-FileCopyrightText: (c) 2024 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models
import Services

@MainActor
@Observable class FoodSearchHelper {
  static let minimumQueryLength = 3

  private let service: FoodDataCentralService

  var query = ""
  var foods: [FoodItem] = []

  var searchTerm: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }
  var isQueryTooShort: Bool { searchTerm.count < Self.minimumQueryLength }

  init(
    service: FoodDataCentralService = FoodDataCentralService(
      apiKey: Secrets.FoodDataCentral.apiKey ?? "")
  ) {
    self.service = service
  }

  // Intended to run inside `.task(id: query)`: each query change cancels the
  // previous call, which also cuts short the debounce sleep.
  func search() async {
    let term = searchTerm
    guard !isQueryTooShort else {
      foods = []
      return
    }
    do { try await Task.sleep(for: .milliseconds(300)) } catch { return }
    let result = await service.searchFoods(for: term)
    // A canceled or superseded search must not overwrite (or clear) results
    // for the query the user is looking at now.
    guard !Task.isCancelled, term == searchTerm else { return }
    foods = result?.foods?.map(FoodItem.init(from:)) ?? []
  }
}
