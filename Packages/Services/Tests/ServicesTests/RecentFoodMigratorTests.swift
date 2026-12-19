//
// SPDX-FileCopyrightText: (c) 2026 Robert Tucker
// SPDX-License-Identifier: MIT
//

import Foundation
import Models
import Services
import SwiftData
import Testing

@Suite("RecentFoodMigrator", .serialized)
@MainActor
struct RecentFoodMigratorTests {

  private static let migrationFlagKey = "RecentFoodMigrationCompleted_v1"

  init() {
    UserDefaults.standard.removeObject(forKey: Self.migrationFlagKey)
  }

  private func makeContainer() throws -> ModelContainer {
    try ModelContainer(
      for: FoodItem.self, FoodNutrient.self, FoodMeasure.self, RecentFood.self,
      configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
  }

  private func insertFood(
    _ context: ModelContext,
    id: Int,
    name: String,
    updatedAt: Date,
    nutrients: [FoodNutrient]? = nil,
    measures: [FoodMeasure]? = nil
  ) {
    let food = FoodItem(
      id: id,
      name: name,
      dataType: "Survey (FNDDS)",
      category: "Vegetables",
      nutrients: nutrients,
      measures: measures
    )
    food.updatedAt = updatedAt
    context.insert(food)
  }

  @Test("migrates FoodItems and computes vitaminKPer100g")
  func migratesAndSumsVitaminK() throws {
    let container = try makeContainer()
    let context = container.mainContext
    let viewedAt = Date(timeIntervalSince1970: 1_700_000_000)
    insertFood(
      context, id: 100, name: "Kale", updatedAt: viewedAt,
      nutrients: [
        FoodNutrient(
          number: "428", name: "Menaquinone-4", unitName: "UG", value: 5),
        FoodNutrient(
          number: "430", name: "Vitamin K", unitName: "UG", value: 74.1),
        FoodNutrient(
          number: "1430", name: "Not Vitamin K", unitName: "UG", value: 9),
        FoodNutrient(
          number: "203", name: "Protein", unitName: "G", value: 2.9)
      ]
    )
    try context.save()

    RecentFoodMigrator.migrateIfNeeded(in: container)

    let recents = try context.fetch(FetchDescriptor<RecentFood>())
    #expect(recents.count == 1)
    #expect(recents[0].fdcId == 100)
    #expect(recents[0].name == "Kale")
    #expect(recents[0].category == "Vegetables")
    #expect(recents[0].dataType == "Survey (FNDDS)")
    #expect(recents[0].viewedAt == viewedAt)
    let vitaminK = recents[0].vitaminKPer100g
    #expect(vitaminK != nil)
    #expect(abs((vitaminK ?? 0) - 79.1) < 0.001)
    #expect(UserDefaults.standard.bool(forKey: Self.migrationFlagKey))
  }

  @Test("stores nil vitaminKPer100g when a food has no Vitamin K")
  func migratesNilVitaminK() throws {
    let container = try makeContainer()
    let context = container.mainContext
    insertFood(
      context, id: 200, name: "Water",
      updatedAt: Date(timeIntervalSince1970: 1_700_000_000),
      nutrients: [
        FoodNutrient(
          number: "255", name: "Water", unitName: "G", value: 99.9)
      ]
    )
    try context.save()

    RecentFoodMigrator.migrateIfNeeded(in: container)

    let recents = try context.fetch(FetchDescriptor<RecentFood>())
    #expect(recents.count == 1)
    #expect(recents[0].vitaminKPer100g == nil)
  }

  @Test("keeps the newest FoodItems up to recentFoodsLimit")
  func honorsRecentFoodsLimit() throws {
    let container = try makeContainer()
    let context = container.mainContext
    // Read the live limit instead of writing UserPreferences.shared:
    // that singleton may already be bound to another suite's container.
    let limit = UserPreferences.shared.recentFoodsLimit
    let base = Date(timeIntervalSince1970: 1_700_000_000)
    for index in 0..<(limit + 1) {
      insertFood(
        context, id: 300 + index, name: "food-\(index)",
        updatedAt: base.addingTimeInterval(TimeInterval(index)))
    }
    try context.save()

    RecentFoodMigrator.migrateIfNeeded(in: container)

    let survivingIds = Set(
      try context.fetch(FetchDescriptor<RecentFood>()).map(\.fdcId))
    let expectedIds = Set((1...limit).map { 300 + $0 })
    #expect(survivingIds == expectedIds)
  }

  @Test("deletes every FoodItem and cascaded nutrient and measure rows")
  func deletesFoodItems() throws {
    let container = try makeContainer()
    let context = container.mainContext
    insertFood(
      context, id: 400, name: "Spinach",
      updatedAt: Date(timeIntervalSince1970: 1_700_000_000),
      nutrients: [
        FoodNutrient(
          number: "430", name: "Vitamin K", unitName: "UG", value: 483)
      ],
      measures: [
        FoodMeasure(id: 1, text: "1 cup", gramWeight: 30, rank: 1)
      ]
    )
    try context.save()

    RecentFoodMigrator.migrateIfNeeded(in: container)

    #expect(try context.fetch(FetchDescriptor<FoodItem>()).isEmpty)
    #expect(try context.fetch(FetchDescriptor<FoodNutrient>()).isEmpty)
    #expect(try context.fetch(FetchDescriptor<FoodMeasure>()).isEmpty)
    #expect(try context.fetch(FetchDescriptor<RecentFood>()).count == 1)
  }

  @Test("second run inserts nothing after the flag is set")
  func secondRunIsIdempotent() throws {
    let container = try makeContainer()
    let context = container.mainContext
    insertFood(
      context, id: 500, name: "Broccoli",
      updatedAt: Date(timeIntervalSince1970: 1_700_000_000),
      nutrients: [
        FoodNutrient(
          number: "430", name: "Vitamin K", unitName: "UG", value: 102)
      ]
    )
    try context.save()

    RecentFoodMigrator.migrateIfNeeded(in: container)
    #expect(try context.fetch(FetchDescriptor<RecentFood>()).count == 1)

    insertFood(
      context, id: 501, name: "Cabbage",
      updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
      nutrients: [
        FoodNutrient(
          number: "430", name: "Vitamin K", unitName: "UG", value: 76)
      ]
    )
    try context.save()

    RecentFoodMigrator.migrateIfNeeded(in: container)

    let recents = try context.fetch(FetchDescriptor<RecentFood>())
    #expect(recents.count == 1)
    #expect(recents[0].fdcId == 500)
    #expect(try context.fetch(FetchDescriptor<FoodItem>()).count == 1)
  }

  @Test("empty store sets the migration flag")
  func emptyStoreSetsFlag() throws {
    let container = try makeContainer()
    let context = container.mainContext

    RecentFoodMigrator.migrateIfNeeded(in: container)

    #expect(try context.fetch(FetchDescriptor<RecentFood>()).isEmpty)
    #expect(try context.fetch(FetchDescriptor<FoodItem>()).isEmpty)
    #expect(UserDefaults.standard.bool(forKey: Self.migrationFlagKey))
  }
}
