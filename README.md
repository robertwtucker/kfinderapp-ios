# KFinder for iOS

[![GitHub Release](https://img.shields.io/github/v/release/robertwtucker/kfinderapp-ios?style=for-the-badge)](https://github.com/robertwtucker/kfinderapp-ios/releases/latest)
[![License](https://img.shields.io/github/license/robertwtucker/kfinderapp-ios.svg?style=for-the-badge)](https://github.com/robertwtucker/kfinderapp-ios/blob/master/LICENSE)
[![Build](https://img.shields.io/github/actions/workflow/status/robertwtucker/kfinderapp-ios/ci.yml?style=for-the-badge)](https://github.com/robertwtucker/kfinderapp-ios/actions/workflows/ci.yml)
[![Issues](https://img.shields.io/github/issues/robertwtucker/kfinderapp-ios?style=for-the-badge)](https://github.com/robertwtucker/kfinderapp-ios/issues)
[![GitHub Repo stars](https://img.shields.io/github/stars/robertwtucker/kfinderapp-ios?style=for-the-badge)](https://github.com/robertwtucker/kfinderapp-ios/stargazers)

KFinder is an iOS app designed to help with two key factors in a successful anti-coagulation therapy program: consistent intake of Vitamin K and regular blood testing.

- Create reminders to promote regular PT/INR testing
- Search the USDA FoodData Central database to find Vitamin K present in foods
- View detailed food composition breakdowns for Vitamin K and other nutrients
- Set a daily Vitamin K target
- Get back to recently viewed foods from the Home screen
- Automatic data and settings sync via iCloud&reg;

[![Download on the App Store](assets/appstore-dl.svg)](https://apps.apple.com/us/app/kfinder/id6738031531)

KFinder requires iOS 18.0 or later. See the [CHANGELOG](CHANGELOG.md) for release history.

## Screenshots

<img src="assets/screenshots/home.png" alt="Home" width="200"> <img src="assets/screenshots/food-search.png" alt="Food search" width="200"> <img src="assets/screenshots/food-details.png" alt="Food details" width="200"> <img src="assets/screenshots/add-reminder.png" alt="Add a test reminder" width="200">

## Privacy

KFinder uses [TelemetryDeck](https://telemetrydeck.com) for privacy-focused usage analytics. See the [privacy policy](https://kfinderapp.com/legal/privacy).

## Building

You need Xcode 26 or later.

1. Get a free API key from [FoodData Central](https://fdc.nal.usda.gov/api-key-signup). Without one, food search fails.
2. Create `KFinder/Secrets.xcconfig` (it is git-ignored):

   ```text
   FDC_API_KEY = <your FoodData Central API key>
   TELEMETRY_DECK_APP_ID =
   ```

   `TELEMETRY_DECK_APP_ID` can stay empty.
3. Open `KFinder.xcodeproj` and run the `KFinder` scheme. Test (⌘U) runs the app and Swift package unit tests.

Lint with `swiftlint --strict` before opening a pull request. PR titles must follow the [Conventional Commits](https://www.conventionalcommits.org) format.

## Background

This project has been an on-going effort to learn/practice the fundamentals of application development for the iOS platform. Iterations have included versions using Swift with UI Kit, RxSwift, React Native and now SwiftUI. Interest areas include:

- SwiftUI
- Application architecture (alternatives to MVVM)
- Testing
- Build automation

The current app uses `@Observable` state, SwiftData with CloudKit sync, EventKit for reminders, and local Swift packages (`Models`, `Services`, `DesignSystem`).

## License

This project is made available under the [MIT](LICENSE) License so that others may also benefit from the things I've learned along the way (not likely, but that's the goal :wink:).

## Acknowledgements

- Data: U.S. Department of Agriculture, Agricultural Research Service. FoodData Central, 2019. [fdc.nal.usda.gov](https://fdc.nal.usda.gov/)
- App Store, iCloud, iPhone and iPad are registered trademarks of Apple Inc.

## Contact

Robert Tucker - [@robertwtucker](https://x.com/robertwtucker)

Project Link: [https://github.com/robertwtucker/kfinderapp-ios](https://github.com/robertwtucker/kfinderapp-ios)
