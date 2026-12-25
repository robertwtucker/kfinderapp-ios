//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Models
import Services
import SwiftUI

extension VitaminKServing {
  /// For example, "High · 58 µg per 78 g".
  var summary: String {
    guard let micrograms else {
      return String(localized: "foods.vitamink.notreported")
    }
    let amount =
      isTrace
      ? String(localized: "foods.vitamink.trace")
      : String(localized: "foods.vitamink.amount \(Self.format(micrograms))")
    let perPortion = String(
      localized: "foods.vitamink.portion \(amount) \(portion)")
    guard let level else { return perPortion }
    return String(localized: "foods.vitamink.level \(level.name) \(perPortion)")
  }

  private var portion: String {
    let grams = Self.format(gramWeight)
    guard let measure else {
      return String(localized: "foods.portion.grams \(grams)")
    }
    return String(localized: "foods.portion.measure \(measure) \(grams)")
  }

  private static func format(_ value: Double) -> String {
    value.formatted(.number.precision(.fractionLength(0...1)))
  }
}

extension VitaminKServing.Level {
  fileprivate var name: String {
    switch self {
    case .low: return String(localized: "foods.vitamink.low")
    case .medium: return String(localized: "foods.vitamink.medium")
    case .high: return String(localized: "foods.vitamink.high")
    }
  }
}

/// One food in a list: its name, category, and Vitamin K per portion. The icon
/// fills by the portion's share of the user's target. It stays one neutral
/// color, because a food with more Vitamin K isn't a bad food.
struct FoodRowView: View {
  @Environment(UserPreferences.self) private var userPreferences

  let name: String
  let category: String?
  let serving: VitaminKServing?

  var body: some View {
    HStack {
      VStack(alignment: .leading) {
        Text(name)
          .font(.headline)
        Text(category ?? "")
          .font(.subheadline)
        if let serving {
          Text(serving.summary)
            .font(.subheadline)
            .padding(.top, 2)
        }
      }
      Spacer()
      if let serving, serving.micrograms != nil {
        Image(
          systemName: "ellipsis.circle",
          variableValue: serving.share(ofTarget: userPreferences.dailyKTarget)
        )
        .symbolRenderingMode(.monochrome)
        .foregroundStyle(.secondary)
        .font(.title)
        .accessibilityHidden(true)
      }
    }
    .padding(.horizontal)
  }
}
