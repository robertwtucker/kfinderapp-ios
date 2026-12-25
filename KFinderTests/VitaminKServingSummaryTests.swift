//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models
import Testing

@testable import KFinder

@Suite("VitaminKServing.summary")
struct VitaminKServingSummaryTests {
  @Test("shows the level, amount, and portion")
  func full() {
    let serving = VitaminKServing(per100g: 74.1, portionGrams: 78)
    #expect(serving.summary == "High · 58 µg per 78 g")
  }

  @Test("shows trace amounts and a household measure")
  func trace() {
    let serving = VitaminKServing(
      per100g: 1.5, portionGrams: 21, measure: "1 slice")
    #expect(serving.summary == "Low · under 1 µg per 1 slice (21 g)")
  }

  @Test("shows no level for zero or without a portion")
  func noLevel() {
    let zero = VitaminKServing(
      per100g: 0, portionGrams: 240, measure: "1 cup")
    #expect(zero.summary == "0 µg per 1 cup (240 g)")
    let noPortion = VitaminKServing(per100g: 15, portionGrams: nil)
    #expect(noPortion.summary == "15 µg per 100 g")
  }

  @Test("says when Vitamin K isn't reported")
  func missing() {
    let serving = VitaminKServing(per100g: nil, portionGrams: 78)
    #expect(serving.summary == "Vitamin K not reported")
  }
}
