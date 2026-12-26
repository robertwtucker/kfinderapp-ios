//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models
import Services
import Testing

// Counts requests seen by the stub (written on the URL loading thread).
private final class Counter: @unchecked Sendable {
  var value = 0
}

// Keeps the last request seen by the stub, with its body.
private final class RequestRecorder: @unchecked Sendable {
  var request: URLRequest?
  var body: Data?

  func record(_ request: URLRequest) {
    self.request = request
    body = request.httpBody ?? request.httpBodyStream.map(Self.read)
  }

  // URLSession hands a URLProtocol the body as a stream, not as `httpBody`.
  private static func read(_ stream: InputStream) -> Data {
    stream.open()
    defer { stream.close() }
    var data = Data()
    var buffer = [UInt8](repeating: 0, count: 1024)
    while true {
      let count = stream.read(&buffer, maxLength: buffer.count)
      guard count > 0 else { return data }
      data.append(buffer, count: count)
    }
  }
}

// Nested in the `.serialized` fetchFood suite so the two never race on the
// shared `MockURLProtocol.responder`.
extension FoodDataCentralServiceTests {

  @Suite("FoodDataCentralService.searchFoods")
  struct SearchFoodsTests {

    private static let searchJSON = Data(
      """
      {
        "totalHits": 1, "currentPage": 1, "totalPages": 1, "pageList": [1],
        "foodSearchCriteria": {"query": "kale"},
        "foods": [
          {"fdcId": 1, "dataType": "Survey (FNDDS)", "description": "Kale, raw"}
        ]
      }
      """.utf8)

    private static let htmlBadRequest = Data(
      "<html><head><title>400 Bad Request</title></head></html>".utf8)

    private func makeService() -> FoodDataCentralService {
      FoodDataCentralService(
        apiKey: "test-key", session: MockURLProtocol.makeSession())
    }

    // Serves `responses` in order (the last one repeats) and counts requests.
    private func stage(_ responses: [(status: Int, body: Data)]) -> Counter {
      let counter = Counter()
      MockURLProtocol.responder = { request in
        let next = responses[min(counter.value, responses.count - 1)]
        counter.value += 1
        let response = HTTPURLResponse(
          url: request.url!, statusCode: next.status,
          httpVersion: nil, headerFields: nil)!
        return MockResponse(response: response, data: next.body, error: nil)
      }
      return counter
    }

    @Test("returns the decoded result on 200")
    func success() async throws {
      let requests = stage([(200, Self.searchJSON)])
      let result = try await makeService().searchFoods(for: "kale")
      #expect(result.foods?.first?.description == "Kale, raw")
      #expect(requests.value == 1)
    }

    @Test("sends the criteria as a POST body, with no parentheses in the URL")
    func sendsPost() async throws {
      let recorder = RequestRecorder()
      MockURLProtocol.responder = { request in
        recorder.record(request)
        let response = HTTPURLResponse(
          url: request.url!, statusCode: 200,
          httpVersion: nil, headerFields: nil)!
        return MockResponse(
          response: response, data: Self.searchJSON, error: nil)
      }

      _ = try await makeService().searchFoods(for: " olive oil ")

      let request = try #require(recorder.request)
      #expect(request.httpMethod == "POST")
      #expect(
        request.url?.absoluteString
          == "https://api.nal.usda.gov/fdc/v1/foods/search")
      #expect(
        request.value(forHTTPHeaderField: "Content-Type") == "application/json")
      #expect(request.value(forHTTPHeaderField: "X-Api-Key") == "test-key")

      let body = try JSONDecoder().decode(
        FoodSearchCriteria.self, from: try #require(recorder.body))
      #expect(body.query == "olive oil")
      #expect(body.dataType == [.survey])
      #expect(body.requireAllWords == true)
      // No sort means FDC's best-match order.
      #expect(body.sortBy == nil)
      #expect(body.sortOrder == nil)
    }

    @Test("retries once after an HTML 400 and returns the retry's result")
    func retriesOnce() async throws {
      let requests = stage([(400, Self.htmlBadRequest), (200, Self.searchJSON)])
      let result = try await makeService().searchFoods(for: "kale")
      #expect(result.totalHits == 1)
      #expect(requests.value == 2)
    }

    @Test("throws unexpectedStatus when the retry also fails")
    func throwsAfterRetry() async throws {
      let requests = stage([(400, Self.htmlBadRequest)])
      await #expect(throws: FoodDataCentralError.unexpectedStatus(400)) {
        _ = try await makeService().searchFoods(for: "kale")
      }
      #expect(requests.value == 2)
    }

    @Test("throws decoding without retrying a malformed 200 body")
    func decodingNotRetried() async throws {
      let requests = stage([(200, Data("{ not json".utf8))])
      await #expect(throws: FoodDataCentralError.decoding) {
        _ = try await makeService().searchFoods(for: "kale")
      }
      #expect(requests.value == 1)
    }

    @Test("throws CancellationError when the calling task is canceled")
    func cancellation() async throws {
      _ = stage([(200, Self.searchJSON)])
      let service = makeService()
      let task = Task { try await service.searchFoods(for: "kale") }
      task.cancel()
      await #expect(throws: CancellationError.self) {
        _ = try await task.value
      }
    }
  }
}
