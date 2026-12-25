//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models
import Services
import Testing

@testable import KFinder

// MARK: - FoodSearchHelper Tests

// Intercepts FDC search requests. `onRequest` runs on the URL loading thread
// before the canned response is returned, so tests can change state while a
// request is in flight.
final class SearchStubURLProtocol: URLProtocol, @unchecked Sendable {
  nonisolated(unsafe) static var requestCount = 0
  nonisolated(unsafe) static var onRequest: (@Sendable () -> Void)?
  // Non-200 statuses are served with FDC's HTML error page as the body.
  nonisolated(unsafe) static var status = 200

  static let body = Data(
    """
    {
      "totalHits": 1, "currentPage": 1, "totalPages": 1, "pageList": [1],
      "foodSearchCriteria": {"query": "kale"},
      "foods": [
        {"fdcId": 1, "dataType": "Survey (FNDDS)", "description": "Kale, raw"}
      ]
    }
    """.utf8)

  override static func canInit(with request: URLRequest) -> Bool { true }
  override static func canonicalRequest(for request: URLRequest) -> URLRequest {
    request
  }

  override func startLoading() {
    Self.requestCount += 1
    Self.onRequest?()
    let response = HTTPURLResponse(
      url: request.url!, statusCode: Self.status, httpVersion: nil,
      headerFields: nil)!
    client?.urlProtocol(
      self, didReceive: response, cacheStoragePolicy: .notAllowed)
    client?.urlProtocol(
      self,
      didLoad: Self.status == 200
        ? Self.body : Data("<html>400 Bad Request</html>".utf8))
    client?.urlProtocolDidFinishLoading(self)
  }

  override func stopLoading() {}
}

// Holds a value observed on the URL loading thread for the test to check.
private final class Observed<Value>: @unchecked Sendable {
  var value: Value?
}

@Suite("FoodSearchHelper", .serialized)
@MainActor
struct FoodSearchHelperTests {
  private let existing = [FoodItem(id: 99, name: "Existing", dataType: "Survey")]

  private func makeHelper(query: String) -> FoodSearchHelper {
    SearchStubURLProtocol.requestCount = 0
    SearchStubURLProtocol.onRequest = nil
    SearchStubURLProtocol.status = 200
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [SearchStubURLProtocol.self]
    let helper = FoodSearchHelper(
      service: FoodDataCentralService(
        apiKey: "test-key", session: URLSession(configuration: config)))
    helper.query = query
    helper.foods = existing
    return helper
  }

  @Test(
    "blank, short, or whitespace-only query clears results without a request",
    arguments: ["", "ka", "   ", " ka \n"])
  func clearsOnShortQuery(query: String) async {
    let helper = makeHelper(query: query)
    await helper.search()
    #expect(helper.foods.isEmpty)
    #expect(SearchStubURLProtocol.requestCount == 0)
  }

  @Test("valid query replaces results with the search response")
  func mapsResults() async {
    let helper = makeHelper(query: "kale")
    await helper.search()
    #expect(helper.foods.map(\.name) == ["Kale, raw"])
  }

  @Test("canceled search keeps the current results")
  func cancelKeepsResults() async {
    let helper = makeHelper(query: "kale")
    let task = Task { await helper.search() }
    task.cancel()
    await task.value
    #expect(helper.foods.map(\.name) == ["Existing"])
    #expect(helper.searchFailed == false)
  }

  @Test("response for a replaced query is ignored")
  func ignoresStaleResponse() async {
    let helper = makeHelper(query: "kale")
    SearchStubURLProtocol.onRequest = {
      DispatchQueue.main.sync {
        MainActor.assumeIsolated { helper.query = "kiwi" }
      }
    }
    await helper.search()
    #expect(helper.foods.map(\.name) == ["Existing"])
  }

  @Test("isSearching is set while the request is in flight, cleared after")
  func searchingDuringRequest() async {
    let helper = makeHelper(query: "kale")
    let inFlight = Observed<Bool>()
    SearchStubURLProtocol.onRequest = {
      inFlight.value = DispatchQueue.main.sync {
        MainActor.assumeIsolated { helper.isSearching }
      }
    }
    await helper.search()
    #expect(inFlight.value == true)
    #expect(helper.isSearching == false)
  }

  @Test("short query clears isSearching")
  func shortQueryClearsSearching() async {
    let helper = makeHelper(query: "ka")
    helper.isSearching = true
    await helper.search()
    #expect(helper.isSearching == false)
  }

  @Test("replaced query leaves isSearching set for the newer search")
  func staleResponseKeepsSearching() async {
    let helper = makeHelper(query: "kale")
    SearchStubURLProtocol.onRequest = {
      DispatchQueue.main.sync {
        MainActor.assumeIsolated { helper.query = "kiwi" }
      }
    }
    await helper.search()
    #expect(helper.isSearching == true)
  }

  @Test("failed search clears results and reports the failure")
  func failureReported() async {
    let helper = makeHelper(query: "kale")
    SearchStubURLProtocol.status = 400
    await helper.search()
    #expect(helper.foods.isEmpty)
    #expect(helper.searchFailed == true)
    #expect(helper.isSearching == false)
  }

  @Test("successful search clears a previous failure")
  func successClearsFailure() async {
    let helper = makeHelper(query: "kale")
    helper.searchFailed = true
    await helper.search()
    #expect(helper.searchFailed == false)
  }

  @Test("short query clears a previous failure")
  func shortQueryClearsFailure() async {
    let helper = makeHelper(query: "ka")
    helper.searchFailed = true
    await helper.search()
    #expect(helper.searchFailed == false)
  }

  @Test("failure for a replaced query is ignored")
  func staleFailureIgnored() async {
    let helper = makeHelper(query: "kale")
    SearchStubURLProtocol.status = 400
    SearchStubURLProtocol.onRequest = {
      DispatchQueue.main.sync {
        MainActor.assumeIsolated { helper.query = "kiwi" }
      }
    }
    await helper.search()
    #expect(helper.searchFailed == false)
    #expect(helper.foods.map(\.name) == ["Existing"])
  }

  // MARK: - reportOutcome

  @Test(
    "reports how a search ended",
    arguments: [
      (failed: false, found: true, AnalyticsEvent.SearchOutcome.results),
      (failed: false, found: false, AnalyticsEvent.SearchOutcome.none),
      (failed: true, found: false, AnalyticsEvent.SearchOutcome.failed)
    ])
  func reportsOutcome(
    failed: Bool, found: Bool, outcome: AnalyticsEvent.SearchOutcome
  ) async {
    var events: [AnalyticsEvent] = []
    let helper = FoodSearchHelper(report: { events.append($0) })
    helper.query = "kale"
    helper.foods = found ? existing : []
    helper.searchFailed = failed
    await helper.reportOutcome(after: .zero)
    #expect(events == [.searchCompleted(outcome)])
  }

  @Test("reports the same search once")
  func reportsOnce() async {
    var events: [AnalyticsEvent] = []
    let helper = FoodSearchHelper(report: { events.append($0) })
    helper.query = "kale"
    helper.foods = existing
    await helper.reportOutcome(after: .zero)
    await helper.reportOutcome(after: .zero)
    #expect(events.count == 1)
    helper.query = "kiwi"
    await helper.reportOutcome(after: .zero)
    #expect(events.count == 2)
  }

  @Test("doesn't report a query that is too short or still searching")
  func skipsUnfinished() async {
    var events: [AnalyticsEvent] = []
    let helper = FoodSearchHelper(report: { events.append($0) })
    helper.query = "ka"
    await helper.reportOutcome(after: .zero)
    helper.query = "kale"
    helper.isSearching = true
    await helper.reportOutcome(after: .zero)
    #expect(events.isEmpty)
  }

  @Test("doesn't report a search the user typed past")
  func skipsCanceled() async {
    var events: [AnalyticsEvent] = []
    let helper = FoodSearchHelper(report: { events.append($0) })
    helper.query = "kale"
    let task = Task { await helper.reportOutcome(after: .seconds(30)) }
    task.cancel()
    await task.value
    #expect(events.isEmpty)
  }
}
