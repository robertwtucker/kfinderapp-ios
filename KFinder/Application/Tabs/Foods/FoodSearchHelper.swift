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
  private let report: (AnalyticsEvent) -> Void
  // Kept on the device, only to avoid counting the same search twice.
  @ObservationIgnored private var lastReported: (term: String, event: AnalyticsEvent)?

  var query = ""
  var foods: [FoodItem] = []
  var isSearching = false
  var searchFailed = false

  var searchTerm: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }
  var isQueryTooShort: Bool { searchTerm.count < Self.minimumQueryLength }

  init(
    service: FoodDataCentralService = FoodDataCentralService(
      apiKey: Secrets.FoodDataCentral.apiKey ?? ""),
    report: @escaping (AnalyticsEvent) -> Void = Analytics.send
  ) {
    self.service = service
    self.report = report
  }

  // Intended to run inside `.task(id: query)`: each query change cancels the
  // previous call, which also cuts short the debounce sleep.
  func search() async {
    let term = searchTerm
    guard !isQueryTooShort else {
      foods = []
      isSearching = false
      searchFailed = false
      return
    }
    // Set before the debounce so "No Results" doesn't flash while waiting.
    isSearching = true
    do { try await Task.sleep(for: .milliseconds(300)) } catch { return }
    // nil means the search failed (after the service's own retry).
    let result = try? await service.searchFoods(for: term)
    // A canceled or superseded search must not overwrite (or clear) results
    // for the query the user is looking at now. It also leaves `isSearching`
    // and `searchFailed` alone: the newer search owns them.
    guard !Task.isCancelled, term == searchTerm else { return }
    foods = result?.foods?.map(FoodItem.init(from:)) ?? []
    searchFailed = result == nil
    isSearching = false
  }

  /// Reports how the search ended, once the user has stopped typing. Run it
  /// after `search()` in the same task, so a query change cancels it.
  func reportOutcome(after delay: Duration = .seconds(2)) async {
    let term = searchTerm
    guard !Task.isCancelled, !isQueryTooShort, !isSearching else { return }
    do { try await Task.sleep(for: delay) } catch { return }
    guard term == searchTerm, !isSearching else { return }
    let outcome: AnalyticsEvent.SearchOutcome =
      searchFailed ? .failed : foods.isEmpty ? .none : .results
    let event = AnalyticsEvent.searchCompleted(outcome)
    // Returning to the Foods tab repeats the search for the same query.
    if let lastReported, lastReported.term == term,
      lastReported.event == event {
      return
    }
    lastReported = (term, event)
    report(event)
  }
}
