# Change Log

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com/)
and this project adheres to [Semantic Versioning](http://semver.org/).

## [Unreleased]

## [v1.5.1] - 2026-12-26

### Fixed

- Food search lists the best matches first instead of A to Z. KFinder shows the first 50 matches, so a search for "spinach" used to leave out "Spinach, raw". ([#171](https://github.com/robertwtucker/kfinderapp-ios/pull/171))
- Food searches no longer fail about half the time. FoodData Central rejects many searches with parentheses in the URL, so KFinder now sends the search in the request body. ([#170](https://github.com/robertwtucker/kfinderapp-ios/pull/170))
- Searches with more than one word reach FoodData Central as typed, and only show foods that match every word, so "olive oil" finds olive oil. ([#170](https://github.com/robertwtucker/kfinderapp-ios/pull/170))

## [v1.5.0] - 2026-12-25

### Added

- Usage analytics report how searches end, whether a food was opened from search or Recent Foods, completed tests, reminders turned on or off, and target changes. They never include foods, search terms, or health values. ([#164](https://github.com/robertwtucker/kfinderapp-ios/pull/164))

### Changed

- Food details show every nutrient for the same portion as the Vitamin K line, and no longer show a separate "100g". A food with no default portion still shows amounts per 100 g. ([#167](https://github.com/robertwtucker/kfinderapp-ios/pull/167))
- Food lists, Recent Foods, and food details show the Vitamin K in USDA's default portion with a Low, Medium, or High level from the FDA's general guide. The icon no longer goes from green to red, and it fills by the portion's share of the daily target. ([#161](https://github.com/robertwtucker/kfinderapp-ios/issues/161))
- Updated TelemetryDeck/SwiftSDK to v3.0.2. Building now needs Xcode 26. ([#164](https://github.com/robertwtucker/kfinderapp-ios/pull/164))
- Docs-only pushes and pull requests skip the macOS CI build. ([#160](https://github.com/robertwtucker/kfinderapp-ios/pull/160))
- A failed CI job prints each Swift Testing failure's recorded issue text, and the live test log streams as the tests run. ([#156](https://github.com/robertwtucker/kfinderapp-ios/pull/156))
- CI test logs name each Swift Testing case, and a failed job uploads the `.xcresult` bundle. ([#151](https://github.com/robertwtucker/kfinderapp-ios/pull/151))
- Food lists and recent foods identify Vitamin K by an exact match on FDC numbers 428, 429, and 430, so a nutrient number such as `1430` is no longer counted as Vitamin K. ([#150](https://github.com/robertwtucker/kfinderapp-ios/pull/150))
- `ModelsTests` and `DesignSystemTests` now run in CI and with ⌘U. Neither was in the `KFinder` scheme's test action before. ([#147](https://github.com/robertwtucker/kfinderapp-ios/pull/147))

### Fixed

- On iPad, the test reminder sheets open tall enough to show Cancel and Save without scrolling.
- The top of the food details screen scrolls with the nutrients, so large accessibility text sizes no longer cut off the portion or the food's other details. ([#168](https://github.com/robertwtucker/kfinderapp-ios/pull/168))
- Recent foods saved from FoodData Central's 2022 release open again, instead of showing "Couldn't load food details". ([#164](https://github.com/robertwtucker/kfinderapp-ios/pull/164))
- A food with less than 1% of the target no longer looks the same as a food with no Vitamin K, and missing Vitamin K data is no longer shown as zero. ([#161](https://github.com/robertwtucker/kfinderapp-ios/issues/161))

### Removed

- The fastlane `screenshots` lane, its Snapfile, and the snapshot UI test. `AGENTS.md` now documents capturing App Store screenshots with `simctl`. ([#158](https://github.com/robertwtucker/kfinderapp-ios/pull/158))

## [v1.4.0] - 2026-12-16

### Added

- Food search shows a loading indicator while a search is in progress, instead of "No Results". ([#130](https://github.com/robertwtucker/kfinderapp-ios/pull/130))
- Food search shows an error with a Try Again button when FoodData Central can't complete a search, instead of "No Results". ([#131](https://github.com/robertwtucker/kfinderapp-ios/pull/131))
- Pull down on Home to refresh the test reminder. KFinder checks Reminders access again and asks iOS to sync from iCloud. ([#137](https://github.com/robertwtucker/kfinderapp-ios/pull/137))
- The test reminder card says when this device doesn't allow Reminders access, with a button that opens Settings ([#136](https://github.com/robertwtucker/kfinderapp-ios/pull/136)), and when the reminder can't be found on this device, which may mean it hasn't synced yet ([#137](https://github.com/robertwtucker/kfinderapp-ios/pull/137)).
- A Bruno collection in `docs/bruno/fdc` reproduces the app's FoodData Central requests for debugging the API. ([`a14adbe`](https://github.com/robertwtucker/kfinderapp-ios/commit/a14adbe))

### Changed

- KFinder finds its test reminder by a marker in the reminder's URL (`kfinder://test-reminder/<id>`), because the EventKit external identifier can change or match more than one reminder. Existing reminders get the marker the first time KFinder finds them. ([#137](https://github.com/robertwtucker/kfinderapp-ios/pull/137))
- The minimum supported iOS version is now 18.0. ([#112](https://github.com/robertwtucker/kfinderapp-ios/pull/112))
- Image views use `scaledToFit()` in place of `aspectRatio(contentMode: .fit)`. ([#119](https://github.com/robertwtucker/kfinderapp-ios/pull/119))
- CI test destinations no longer pin simulator OS versions that drift with the runner image, and the SwiftLint version is now pinned in the lint workflow. ([#111](https://github.com/robertwtucker/kfinderapp-ios/pull/111), [#115](https://github.com/robertwtucker/kfinderapp-ios/pull/115), [#122](https://github.com/robertwtucker/kfinderapp-ios/pull/122))
- `FoodDataCentralService.searchFoods(for:)` now throws `FoodDataCentralError` (matching `fetchFood`) instead of returning `nil`, and retries a failed request once. ([#131](https://github.com/robertwtucker/kfinderapp-ios/pull/131))
- CI: SwiftLint runs on `ubuntu-24.04`, because the SwiftLint Linux binary needs `libxml2.so.2`, which `ubuntu-latest` (26.04) no longer ships; removing the pin is tracked in [#129](https://github.com/robertwtucker/kfinderapp-ios/issues/129). The PR title check runs on `pull_request`, because GitHub now blocks `pull_request_target` on public repositories by default. The Swift CodeQL scan runs on pushes to `master` and weekly instead of on every PR, and docs-only pushes skip CodeQL. ([`5f22bfc`](https://github.com/robertwtucker/kfinderapp-ios/commit/5f22bfc), [`fc0c920`](https://github.com/robertwtucker/kfinderapp-ios/commit/fc0c920), [`bdfc6cc`](https://github.com/robertwtucker/kfinderapp-ios/commit/bdfc6cc))
- The CI workflow now declares least-privilege `permissions:` (read-only repository contents). ([`8f6837f`](https://github.com/robertwtucker/kfinderapp-ios/commit/8f6837f))
- Updated fastlane and the CI actions (`actions/checkout` v7, `actions/cache` v6). ([#108](https://github.com/robertwtucker/kfinderapp-ios/pull/108), [#110](https://github.com/robertwtucker/kfinderapp-ios/pull/110), [#114](https://github.com/robertwtucker/kfinderapp-ios/pull/114), [#116](https://github.com/robertwtucker/kfinderapp-ios/pull/116), [#117](https://github.com/robertwtucker/kfinderapp-ios/pull/117), [#118](https://github.com/robertwtucker/kfinderapp-ios/pull/118), [#121](https://github.com/robertwtucker/kfinderapp-ios/pull/121), [#123](https://github.com/robertwtucker/kfinderapp-ios/pull/123), [#124](https://github.com/robertwtucker/kfinderapp-ios/pull/124))

### Fixed

- Food search only shows results for the current query. Out-of-order or canceled responses no longer overwrite or clear newer results, clearing the search field clears the results, whitespace-only queries no longer reach the API, and searches are debounced while typing. ([#128](https://github.com/robertwtucker/kfinderapp-ios/pull/128))
- Food searches no longer show "No Results" for foods that exist when FoodData Central intermittently answers with an HTML `400 Bad Request`. The request is retried once, and if it still fails, the new error state is shown. ([#131](https://github.com/robertwtucker/kfinderapp-ios/pull/131))
- KFinder no longer forgets the test reminder when it can't find or read it on a device, for example before iCloud has synced it. The stored ID is kept, the store-change listener keeps running after a miss, and denying Reminders access on one device no longer turns test reminders off on the others. ([#136](https://github.com/robertwtucker/kfinderapp-ios/pull/136))
- Editing the test reminder no longer creates a second reminder when KFinder can't find the first; the edit fails instead. ([#137](https://github.com/robertwtucker/kfinderapp-ios/pull/137))
- The test reminder's date now goes to both its due date and its alarm, as the Reminders app writes it. A date changed in KFinder no longer leaves an older due date behind in Reminders, a reminder with Time turned off in Reminders reads as 8:00 AM instead of "can't find", and editing in KFinder no longer moves the reminder back to the default list. ([#139](https://github.com/robertwtucker/kfinderapp-ios/pull/139))
- Typing a reminder title in the Add or Edit Test Reminder sheet no longer pushes the top of the sheet, including the title field, off screen. ([#142](https://github.com/robertwtucker/kfinderapp-ios/issues/142))

## [v1.3.0] - 2026-06-14

### Changed

- Recently viewed foods are now stored in a dedicated `RecentFood` SwiftData model, separate from the cached `FoodItem` graph. Existing `FoodItem`-as-Recent records are migrated automatically on first launch. ([#92](https://github.com/robertwtucker/kfinderapp-ios/pull/92), [#97](https://github.com/robertwtucker/kfinderapp-ios/pull/97))
- The `recentFoodsLimit` setting now bounds the underlying store, not just the query, so the Recents list cannot grow past the configured size. ([#102](https://github.com/robertwtucker/kfinderapp-ios/pull/102))
- Tapping a recent food rehydrates the full record via `FoodDataCentralService.fetchFood`, ensuring nutrient and measure data is current. ([#105](https://github.com/robertwtucker/kfinderapp-ios/pull/105))
- `UserPreferences` is now testable, and `ServicesTests` runs in CI. ([#106](https://github.com/robertwtucker/kfinderapp-ios/pull/106))
- CI now caches Xcode `DerivedData` (via `irgaly/xcode-cache`) and SwiftPM dependencies for faster builds. ([#99](https://github.com/robertwtucker/kfinderapp-ios/pull/99), [#107](https://github.com/robertwtucker/kfinderapp-ios/pull/107))

## [v1.2.1] - 2026-06-08

### Fixed

- Recently viewed foods no longer accumulate indefinitely in the SwiftData + CloudKit store. The `recentFoodsLimit` setting now prunes excess `FoodItem` records (with full nutrients and measures) from storage (oldest first by `updatedAt`). Pruning is enforced after viewing a food, on limit changes, and at launch. ([#87](https://github.com/robertwtucker/kfinderapp-ios/pull/87))

### Changed

- Updated TelemetryDeck/SwiftSDK to v2.12.0 ([#83](https://github.com/robertwtucker/kfinderapp-ios/pull/83))

## [v1.2.0] - 2026-02-25

### Added

- Unit tests now run with builds to help detect regressions ([#79](https://github.com/robertwtucker/kfinderapp-ios/issues/79))
- SwiftData is now used to sync settings ([#77](https://github.com/robertwtucker/kfinderapp-ios/issues/77))

### Changed

- Updated app package dependencies ([#80](https://github.com/robertwtucker/kfinderapp-ios/issues/80),[#65](https://github.com/robertwtucker/kfinderapp-ios/issues/65))
- Updated CI workflows and dependencies ([#76](https://github.com/robertwtucker/kfinderapp-ios/issues/76),
  [#74](https://github.com/robertwtucker/kfinderapp-ios/issues/74),
  [#73](https://github.com/robertwtucker/kfinderapp-ios/issues/73),
  [#72](https://github.com/robertwtucker/kfinderapp-ios/issues/72),
  [#71](https://github.com/robertwtucker/kfinderapp-ios/issues/71),
  [#70](https://github.com/robertwtucker/kfinderapp-ios/issues/70))

## [v1.1.3] - 2024-12-14

### Added

- Reminders can now be edited and completed directly in the app ([#63](https://github.com/robertwtucker/kfinderapp-ios/pull/63))

## [v1.1.2] - 2024-11-27

### Changed

- Food search now happens asynchronously while typing ([#61](https://github.com/robertwtucker/kfinderapp-ios/issues/61))

## [v1.1.1] - 2024-11-22

### Fixed

- iPad needs extra padding around Add Reminder sheet ([#58](https://github.com/robertwtucker/kfinderapp-ios/issues/58))

## [v1.1.0] - 2024-11-22

### Added

- Added basic error handling with alerts ([#56](https://github.com/robertwtucker/kfinderapp-ios/issues/56))
- Made testing reminder title editable, added configuration setting to save
  a default ([#55](https://github.com/robertwtucker/kfinderapp-ios/issues/55))
- Added `TelemetryDeck` for analytics ([#53](https://github.com/robertwtucker/kfinderapp-ios/issues/53))

### Changed

- Refactored several aspects of reminder handling ([#55](https://github.com/robertwtucker/kfinderapp-ios/issues/55))

## [v1.0.2] - 2024-11-17

### Fixed

- Added `nonstrict-hq/CloudStorage` to sync user settings in iCloud ([#51](https://github.com/robertwtucker/kfinderapp-ios/pull/51))

## [v1.0.1] - 2024-11-17

### Changed

- Updated in-app links to use legal docs on website ([#47](https://github.com/robertwtucker/kfinderapp-ios/pull/47))

### Fixed

- Improved reminder handling and display ([#44](https://github.com/robertwtucker/kfinderapp-ios/pull/44))
- Adjusted view padding when recent foods list is empty ([#43](https://github.com/robertwtucker/kfinderapp-ios/pull/43))

## [v1.0.0] - 2024-11-15

Initial beta release to TestFlight

### Added

- Use fastlane to support beta and release distribution ([#39](https://github.com/robertwtucker/kfinderapp-ios/pull/39))

## [v0.5.0] - 2024-11-13

Feature-complete MVP to begin testing for release in the app store.

### Added

- Added CI and code scanning scripts ([#28](https://github.com/robertwtucker/kfinderapp-ios/pull/28))
- Feature to create and track PT/INR testing reminders ([#32](https://github.com/robertwtucker/kfinderapp-ios/pull/32),
  [#25](https://github.com/robertwtucker/kfinderapp-ios/pull/25))
- Support for listing configurable number of most-recently viewed foods ([#35](https://github.com/robertwtucker/kfinderapp-ios/pull/35),
  [#26](https://github.com/robertwtucker/kfinderapp-ios/pull/26),
  [#22](https://github.com/robertwtucker/kfinderapp-ios/pull/22))
- Synchronized storage with SwiftData and CloudKit ([#17](https://github.com/robertwtucker/kfinderapp-ios/pull/17))

### Changed

- Refactored app directory structure, moved shared components to internal
  packages
- Updated to Xcode 16 and Swift 6 ([#15](https://github.com/robertwtucker/kfinderapp-ios/pull/15))

## [v0.4.0] - 2023-11-09

### Changed

- Rewrote using SwiftUI and Swift 5

## [v0.3.0] - 2017-02-15

Began migration to a tab-based interface -- currently Home, Search and Settings.

### Added

- Home Tab placeholder (the dashboard/info is still TBD)
- Settings Tab with acknowledgements page and application version display (the
  account section is currently non-functional)
- Switch toggles the display of the serving weight between metric and imperial
  units (Settings Tab)

### Changed

- Main UI now tab-based to facilitate adding functionality incrementally
- Search functionality moved to Search Tab
- Switched license to Apache 2.0
- Updated RxSwift to v3.2.0 and Realm to v2.4.2

## [v0.2.1] - 2016-12-30

Testing hotfix workflow with some items that were missed before shipping 0.2.0.

### Fixed

- Acknowledgements for new libraries omitted from the NOTICE file
- Reference link in the Change Log for the current release is broken

## [v0.2.0] - 2016-12-30

Reimplemented prototype using Reactive Programming principles and an architecture
based on the Model-View-ViewModel pattern

### Added

- Framework dependencies: [RxSwift](https://github.com/ReactiveX/RxSwift)/RxCocoa,
  [RxRealm](https://github.com/RxSwiftCommunity/RxRealm)
- Change log

### Changed

- Updated RxSwift and RxCocoa from v3.0.1 to v3.1.0

## v0.1.0 - 2016-12-26

Initial prototype with basic search and display

### Added

- [CSV.swift](https://github.com/yaslab/CSV.swift) library for parsing the
  USDA's food data on first run
- Continuous integration (CI) build support with [Travis CI](https://travis-ci.org/robertwtucker/kfinderapp-ios)

### Changed

- Switched from [Carthage](https://github.com/Carthage/Carthage) to
  [CocoaPods](https://cocoapods.org/about) for dependency management
- Replaced CoreData with [Realm](https://realm.io/)

[Unreleased]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.5.1...HEAD
[v1.5.1]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.5.0...v1.5.1
[v1.5.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.4.0...v1.5.0
[v1.4.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.3.0...v1.4.0
[v1.3.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.2.1...v1.3.0
[v1.2.1]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.2.0...v1.2.1
[v1.2.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.1.3...v1.2.0
[v1.1.3]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.1.2...v1.1.3
[v1.1.2]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.1.1...v1.1.2
[v1.1.1]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.1.0...v1.1.1
[v1.1.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.0.2...v1.1.0
[v1.0.2]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.0.1...v1.0.2
[v1.0.1]: https://github.com/robertwtucker/kfinderapp-ios/compare/v1.0.0...v1.0.1
[v1.0.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v0.5.0...v1.0.0
[v0.5.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v0.4.0...v0.5.0
[v0.4.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v0.3.0...v0.4.0
[v0.3.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v0.2.1...v0.3.0
[v0.2.1]: https://github.com/robertwtucker/kfinderapp-ios/compare/v0.2.0...v0.2.1
[v0.2.0]: https://github.com/robertwtucker/kfinderapp-ios/compare/v0.1.0...v0.2.0
