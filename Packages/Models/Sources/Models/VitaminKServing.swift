//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation

/// How much Vitamin K a portion of a food has, and which level that is.
public struct VitaminKServing: Equatable, Sendable {
  /// The FDA's general guide to percent Daily Value, per serving: 5% or less
  /// is low and 20% or more is high. It has no name for the range between.
  /// https://www.fda.gov/food/nutrition-facts-label/lows-and-highs-percent-daily-value-nutrition-facts-label
  public enum Level: Sendable {
    case low, medium, high

    static let dailyValue = 120.0

    init(micrograms: Double) {
      switch micrograms {
      case ...(Self.dailyValue * 0.05): self = .low
      case (Self.dailyValue * 0.2)...: self = .high
      default: self = .medium
      }
    }
  }

  /// Rounded the way it's shown, so the level always matches the number the
  /// user sees. `nil` when FoodData Central doesn't report Vitamin K.
  public let micrograms: Double?
  /// More than zero, but less than 1 µg.
  public let isTrace: Bool
  public let gramWeight: Double
  /// A household measure for the portion, such as "1 slice".
  public let measure: String?
  /// `nil` when there's no Vitamin K, no report, or no portion to judge by.
  public let level: Level?

  /// `portionGrams` is `nil` when the food has no default portion. The amount
  /// is then for 100 g, which isn't a serving, so it gets no level.
  public init(per100g: Double?, portionGrams: Double?, measure: String? = nil) {
    let hasPortion = (portionGrams ?? 0) > 0
    gramWeight = hasPortion ? portionGrams ?? 100 : 100
    self.measure = hasPortion ? measure : nil

    guard let per100g else {
      micrograms = nil
      isTrace = false
      level = nil
      return
    }
    let exact = per100g * gramWeight / 100
    // One decimal place below 10 µg, none above.
    let rounded = exact < 10 ? (exact * 10).rounded() / 10 : exact.rounded()
    micrograms = rounded
    isTrace = exact > 0 && rounded < 1
    level = hasPortion && exact > 0 ? Level(micrograms: rounded) : nil
  }

  public func share(ofTarget target: Double) -> Double {
    guard let micrograms, target > 0 else { return 0 }
    return micrograms / target
  }
}

extension FoodItem {
  // USDA's survey data has a default portion for nearly every food, used when
  // someone couldn't say how much they ate.
  static let defaultPortionText = "Quantity not specified"

  /// The default portion, named by a household measure of the same weight when
  /// the food has one.
  public var defaultPortion: (gramWeight: Double, measure: String?)? {
    guard
      let portion = measures?.first(where: {
        $0.text == Self.defaultPortionText && $0.gramWeight > 0
      })
    else { return nil }
    let measure = measures?
      .filter {
        $0.text != Self.defaultPortionText && !$0.text.isEmpty
          && abs($0.gramWeight - portion.gramWeight) < 0.01
      }
      .min { $0.rank < $1.rank }
    return (portion.gramWeight, measure?.text)
  }

  public var reportsVitaminK: Bool {
    nutrients?.contains(where: \.isVitaminK) ?? false
  }

  public var vitaminKServing: VitaminKServing {
    let portion = defaultPortion
    return VitaminKServing(
      per100g: reportsVitaminK
        ? RecentFood.vitaminKPer100g(from: nutrients) ?? 0 : nil,
      portionGrams: portion?.gramWeight,
      measure: portion?.measure)
  }
}

extension RecentFood {
  /// `nil` for a food saved before portions were stored if its amount was
  /// zero, because that could also mean Vitamin K wasn't reported.
  public var vitaminKServing: VitaminKServing? {
    let amount = vitaminKPer100g ?? 0
    if reportsVitaminK == nil && amount == 0 { return nil }
    return VitaminKServing(
      per100g: reportsVitaminK == false ? nil : amount,
      portionGrams: portionGrams,
      measure: portionMeasure)
  }
}
