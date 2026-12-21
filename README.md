<h1 align="center">Cat Paywall Flutter</h1>

<p align="center">
  <a href="https://opensource.org/licenses/Apache-2.0"><img alt="License" src="https://img.shields.io/badge/License-Apache%202.0-blue.svg"/></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.47-02569B.svg?style=flat"/>
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.13-0175C2.svg?style=flat"/>
  <a href="https://github.com/RevenueCat/cat-paywall-flutter/actions/workflows/build.yml"><img alt="Build" src="https://github.com/RevenueCat/cat-paywall-flutter/actions/workflows/build.yml/badge.svg"/></a>
</p>

🐈 **Cat Paywall Flutter** is the Flutter counterpart of [Cat Paywall Compose](https://github.com/RevenueCat/cat-paywall-compose) (Android), [Cat Paywall SwiftUI](https://github.com/RevenueCat/cat-paywall-swiftui) (iOS), [Cat Paywall KMP](https://github.com/RevenueCat/cat-paywall-kmp) and [Cat Paywall React Native](https://github.com/RevenueCat/cat-paywalls-react-native). It shows you how to build in-app subscriptions and server-driven paywalls for the App Store and Google Play from one Dart codebase, using [RevenueCat's Flutter SDK (`purchases_flutter`)](https://github.com/RevenueCat/purchases-flutter).

It is a port of the same **"Cat Articles"** demo: read cat articles, with **3 free articles per day** for non-subscribers and the `premium` entitlement unlocking unlimited reading, premium-only articles and bookmarks.

The purpose of this repository is to demonstrate the following:

- In-app purchases (subscriptions) on iOS and Android via RevenueCat.
- A **server-driven paywall** built with RevenueCat's Paywall Editor, both embedded (`PaywallView`) and presented (`RevenueCatUI.presentPaywall()`), plus a custom **slide-to-subscribe** purchase flow with the idle, loading, success and error states of RevenueCat's [slide-to-unlock](https://github.com/RevenueCat/slide-to-unlock).
- **Exit offers**: a second paywall RevenueCat shows when a user leaves the first one without buying.
- **Targeting by Checkpoint**: the dashboard decides which Flow, if any, a reader sees when they open an article or tap a bookmark.
- Checking user **entitlements** with a live `CustomerInfo` listener and gating features accordingly.
- RevenueCat's **Customer Center** for subscription management.
- A layout of `core` and `feature` folders that mirrors the sibling samples' modules.

## 📷 Previews

<p align="center">
<img src="arts/0.png" alt="Home" width="265px"/>
<img src="arts/1.png" alt="Article" width="265px"/>
<img src="arts/2.png" alt="Promo sheet" width="265px"/>
</p>

<p align="center">
<img src="arts/3.png" alt="Paywall" width="265px"/>
<img src="arts/4.png" alt="Exit offer" width="265px"/>
<img src="arts/5.png" alt="Subscriptions" width="265px"/>
</p>

<a href="https://www.revenuecat.com/docs/getting-started/quickstart?utm_medium=organic&utm_source=github&utm_campaign=advocate">
<img src="https://github.com/user-attachments/assets/28d587ad-787a-4f67-9e33-2768a631c6e5" align="right" width="12%"/>
</a>

## 🐈 RevenueCat In-App Purchase SDK

Cat Paywall Flutter is built using the [RevenueCat SDK for Flutter](https://www.revenuecat.com/docs/getting-started/installation/flutter?utm_medium=organic&utm_source=github&utm_campaign=advocate) to implement in-app subscriptions and a paywall system on top of StoreKit and Google Play Billing. [RevenueCat](https://www.revenuecat.com?utm_medium=organic&utm_source=github&utm_campaign=advocate) handles first-party purchases, manages customer data, supports A/B testing, and provides source-of-truth analytics across platforms.

## 💻 Codelab

This sample pairs with RevenueCat's codelabs. Follow them to set up the stores and the dashboard, and to learn the SDK end to end:

1. [Flutter In-App Purchases & Paywalls](https://revenuecat.github.io/codelabs/flutter.html): integrate the Flutter SDK, implement in-app purchases, distinguish paying vs. non-paying users, and build a server-driven paywall screen.
2. [RevenueCat App Store Integration](https://revenuecat.github.io/codelabs/app-store/index.html) and [RevenueCat Google Play Integration](https://revenuecat.github.io/codelabs/google-play.html#0): configure products in each store, connect them to the RevenueCat dashboard, and understand **Product / Offering / Package / Entitlement**.

## 🛠 Tech Stack & Open Source Libraries

- [Flutter 3.47](https://docs.flutter.dev) and Dart 3.13, with Material 3 and a light and dark theme.
- [RevenueCat `purchases_flutter` and `purchases_ui_flutter`](https://github.com/RevenueCat/purchases-flutter) (`12.5.0`): in-app subscriptions, server-driven paywalls, exit offers, checkpoints and the Customer Center.
- [Riverpod 3](https://riverpod.dev) (`flutter_riverpod`, no code generation) for app state, and [go_router](https://pub.dev/packages/go_router) for one stack of routes that mirrors the sibling samples.
- [cached_network_image](https://pub.dev/packages/cached_network_image) for cached article covers, and [http](https://pub.dev/packages/http) for the article feed.
- [shared_preferences](https://pub.dev/packages/shared_preferences) for the reading quota and bookmarks, under the same key names as the sibling samples (shared_preferences adds a `flutter.` prefix on the device).
- `flutter_test` unit and widget tests that answer the SDK's method channels, so they run RevenueCat's real Dart code without a device.

## 🔨 How to Build This Project

You need Flutter 3.47.8 or later (CI pins 3.47.9, the version this sample is verified with), Xcode 26 for iOS, and Android Studio with JDK 17 or later for Android. CocoaPods is not needed: RevenueCat installs through Swift Package Manager (see [Why Swift Package Manager and iOS 15](#-why-swift-package-manager-and-ios-15)).

1. Configure your RevenueCat dashboard and store products by following the codelabs above. Then create an [Offering](https://www.revenuecat.com/docs/offerings/overview?utm_medium=organic&utm_source=github&utm_campaign=advocate) with a [Paywall](https://www.revenuecat.com/docs/tools/paywalls?utm_medium=organic&utm_source=github&utm_campaign=advocate), and attach your products to an entitlement named `premium`. The [dashboard setup guide](docs/setup-guide/README.md) walks you through every step.

2. Install the dependencies:

   ```bash
   flutter pub get
   ```

3. In the **API Keys** tab of your RevenueCat dashboard, copy the public SDK keys and put them in an `env.json` file (gitignored):

   ```bash
   cp env.example.json env.json
   ```

   ```json
   {
     "REVENUECAT_IOS_API_KEY": "appl_...",
     "REVENUECAT_ANDROID_API_KEY": "goog_..."
   }
   ```

   A [Test Store](https://www.revenuecat.com/docs/test-and-launch/sandbox/test-store?utm_medium=organic&utm_source=github&utm_campaign=advocate) key (`test_...`) works on both platforms while you develop, without any store setup: put the same `test_` key in both `REVENUECAT_IOS_API_KEY` and `REVENUECAT_ANDROID_API_KEY`. Test Store keys only run in debug builds.

4. Change the iOS bundle identifier (`PRODUCT_BUNDLE_IDENTIFIER` in Xcode, under **Runner** > **Signing & Capabilities**) and the Android `applicationId` in [`android/app/build.gradle.kts`](android/app/build.gradle.kts) to match the apps you configured in your RevenueCat dashboard. Both are `com.revenuecat.catpaywalls.flutter`.

5. Run the app on a simulator, emulator or device, passing the keys:

   ```bash
   flutter run --dart-define-from-file=env.json
   ```

   The keys are compile-time constants, so after you edit `env.json`, stop the app and run this command again. A hot reload or hot restart does not pick them up.

> The article feed loads from a public gist, so it shows without an API key. A red banner names the missing key, and the RevenueCat screens explain what to set, until a key is configured. Article taps on Home and bookmark taps go through checkpoints, which need a configured SDK and one successful configuration fetch: without a key they show a **Checkpoint unavailable** alert, and on a first launch offline the SDK shows its configuration error.

## 💎 Premium-only Articles

Some articles are reserved for subscribers. The flag comes from the article feed itself: the pinned gist revision marks three articles with `"premium": true`, and every other article omits the key, which decodes as `false` (see [`article.dart`](lib/core/model/article.dart)).

One pure function, [`resolveHomeArticleRoute`](lib/core/model/article_access.dart), decides what tapping an article on the home grid does:

1. The article is premium and the `premium` entitlement is not active: show the premium paywall. The daily quota of 3 free articles never gates premium articles.
2. Otherwise: run the `article_opened` checkpoint, which opens the article once it passes (see [Targeting by Checkpoint](#-targeting-by-checkpoint)).

Bookmarks apply the same premium check and open everything else directly, so a lapsed subscriber tapping a bookmarked premium article gets the premium paywall. Premium articles show a **Premium** pill, with a lock while the user is not subscribed. Bookmarking itself is a premium feature.

The premium paywall lives in [`premium_article_paywall.dart`](lib/feature/paywalls/premium_article_paywall.dart), shared by Home and Bookmarks. It presents the current offering with `RevenueCatUI.presentPaywall()`. When a purchase or restore activates `premium`, the tapped article opens once the paywall is gone; closing it without buying keeps the user where they were. The unlock is read from `CustomerInfo`, not from the `PaywallResult`: on Android, closing an exit offer after a restore reports `cancelled` although `premium` is active.

## 🚪 Exit Offers

An exit offer is a second paywall that RevenueCat shows when a user closes your paywall without purchasing, for example with a discount. The premium paywall uses `RevenueCatUI.presentPaywall()`, the presentation API that supports exit offers on both iOS and Android. The SDK shows the exit offer by itself, so the app needs no extra code, and the future completes after the exit offer is gone: a purchase made from the exit offer unlocks the article just like one made from the main paywall.

The paywall screen behind the **Join Cat Articles** buttons embeds `PaywallView` under the slide-to-subscribe control, and embedded paywalls do not show exit offers. Neither do Flows served at a checkpoint, which is why premium-only articles stay on `presentPaywall()`.

To set one up in the RevenueCat dashboard:

1. Create a second Offering for the exit offer and [give it its own paywall](https://www.revenuecat.com/docs/tools/paywalls/creating-paywalls?utm_medium=organic&utm_source=github&utm_campaign=advocate).
2. Open the main paywall (the one attached to your current Offering), go to its **Paywall settings**, and choose the new Offering as the **Exit offer**.

## 🎯 Targeting by Checkpoint

A checkpoint is a named moment in the app. The app calls `RevenueCatUI.checkpoint()` there, Targeting rules in the dashboard decide which Flow to show first, and the app continues once the checkpoint passes. The wiring lives in [`checkpoints.dart`](lib/feature/paywalls/checkpoints.dart), and the names in [`lib/core/model/checkpoints.dart`](lib/core/model/checkpoints.dart).

| Checkpoint        | When                                                                              | Then                                               |
| ----------------- | --------------------------------------------------------------------------------- | -------------------------------------------------- |
| `article_opened`  | A reader taps an article on Home, except a premium-only article without `premium` | Opens the article, if Home is still on top         |
| `bookmark_tapped` | A reader taps a bookmark, on Home or in an article                                | Sets the tapped state, only if `premium` is active |

`article_opened` sends the boolean custom variable `daily_limit_reached`, true once today's free reads reach 3. Rules compare number variables only for equality, so the app keeps the threshold and the dashboard decides what to show at the limit. `bookmark_tapped` re-checks `premium` with `CheckpointResult.hasEntitlement`, on the `CustomerInfo` the checkpoint returns, so bookmarks stay a premium feature whatever the dashboard serves. The bookmark state is fixed at tap time, so a double tap whose checkpoints both pass cannot cancel itself out.

Premium-only articles do not use a checkpoint: Flows served at a checkpoint never show exit offers, so they keep `presentPaywall()` and its exit offer.

With no rules, every checkpoint passes right away. Free articles then open past the daily quota, where the article screen's own daily limit block applies, and bookmark taps do nothing for readers without `premium`.

Checkpoints fail closed. Backing out of a hard paywall, or an SDK error such as rules that were never fetched, never runs the continuation: the article does not open and nothing is bookmarked. Without an API key the app shows a **Checkpoint unavailable** alert instead of calling the SDK. The checkpoint API in `purchases_ui_flutter` is marked experimental. To create the variable, the Flow and the two rules, follow the [dashboard setup guide](docs/setup-guide/08-checkpoints.md).

## 📦 Why Swift Package Manager and iOS 15

`purchases_flutter` 12 dropped CocoaPods support: RevenueCat's iOS dependencies install only through Swift Package Manager. Flutter 3.44 and later enable Swift Package Manager by default, so this project has no `Podfile`, and `flutter build ios` resolves `purchases-hybrid-common` and `purchases-ios` as Swift packages. If another plugin you add still needs CocoaPods, Flutter installs that one plugin through CocoaPods and keeps RevenueCat on Swift Package Manager. See RevenueCat's [CocoaPods to Swift Package Manager migration guide](https://www.revenuecat.com/docs/sdk-guides/flutter-cocoapods-to-spm-migration?utm_medium=organic&utm_source=github&utm_campaign=advocate) for existing apps.

The iOS deployment target is 15.0, the minimum for RevenueCat's paywalls, Customer Center and checkpoints.

On Android, `MainActivity` extends `FlutterFragmentActivity`, which RevenueCat's paywalls need, and keeps the `singleTop` launch mode, so a purchase is not cancelled while the user verifies payment in another app.

## 🏛️ Architecture

The `lib` folder mirrors the module split of the Compose, SwiftUI, KMP and React Native samples, with `main.dart`, `app.dart` and `router.dart` on top:

<p align="center">
<img src="arts/architecture.png" alt="Module dependency graph" />
</p>

Arrows point from a module to its dependencies, drawn from the imports under `lib`; indirect dependencies are omitted. Feature modules use **purchases_ui_flutter** for the paywalls, the checkpoints and the Customer Center. Home and Bookmarks reach the premium paywall, and Home and Article reach the checkpoints, through `feature/paywalls`. Every call into the core **purchases_flutter** SDK stays in `core/data`: [`purchases.dart`](lib/core/data/purchases.dart) wraps the calls the screens make, and [`entitlement_provider.dart`](lib/core/data/entitlement_provider.dart) registers the CustomerInfo listener. Features import only the SDK's model types, such as `Offering` and `Package`.

- `core/model`: the article, the access rules (`resolveHomeArticleRoute`, `requiresPremiumPaywall`, `isDailyLimitReached`) and the checkpoint names. No SDK calls and no widgets.
- `core/network`: the article feed.
- `core/data`: the RevenueCat calls, and the Riverpod providers for the entitlement, the reading quota, the bookmarks and the articles.
- `core/designsystem`: the theme and the shared widgets, including the slide-to-subscribe control.
- `core/navigation`: the routes, the router as a provider, and `showRootAlert`, which draws its dialog with `core/designsystem`.
- `feature/*`: one folder per screen.

State flows down through Riverpod providers in `core/data`; events flow up from the screens. [`EntitlementNotifier`](lib/core/data/entitlement_provider.dart) keeps one live `CustomerInfo` (an initial read plus the SDK's update listener), so every screen reacts to purchases, restores, logins and logouts without manual refreshes. The checkpoints and the premium paywall are app-scoped providers rather than screen state, because their continuations can finish after the screen that started them is gone.

## ✅ Tests

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

The tests for the checkpoints and the premium paywall answer RevenueCat's method channels instead of mocking the app's own code ([`fake_revenuecat.dart`](test/support/fake_revenuecat.dart)), so the checkpoint arguments are encoded and the `CustomerInfo` results decoded by the real SDK. CI runs these checks and builds the Android APK and the iOS simulator app on every pull request.

## 🤝 Contribution

Anyone can contribute and improve this project following the [Contributing Guideline](CONTRIBUTING.md).

## 📄 Image Credits

All cat images used in this demo project are copyrighted and belong to [Unsplash](https://unsplash.com/).

## Find this repository useful? 😻

Support it by joining **[stargazers](https://github.com/RevenueCat/cat-paywall-flutter/stargazers)** for this repository. :star: <br>
Also, **[follow the main contributor](https://github.com/skydoves)** on GitHub for the next creations! 🤩

# License

```xml
Copyright (c) 2026 RevenueCat, Inc.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

   http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```
