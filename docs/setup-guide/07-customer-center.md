# 7. Customer Center

## Goal

Let readers manage their subscription inside the app with RevenueCat's Customer Center. The app shows it on the Account screen once the reader is signed in. Customer Center is available on Pro and Enterprise plans.

## Steps

1. In the sidebar, open **Lifecycle** > **Customer Center**. If your plan does not include it, the page shows **Unlock Customer Center** instead.
2. Review the **Configuration**, **Appearance** and **Localization** tabs. The default configuration works as is: cancellation and missing purchases on both platforms, plus refund requests and plan changes on iOS, with a feedback survey on cancellation.
3. Optional: set a support email and adjust the paths and surveys. Promotional offers in Customer Center need offers created in App Store Connect and Google Play Console, so skip them while you use the Test Store.

See [Configure Customer Center](https://www.revenuecat.com/docs/tools/customer-center/customer-center-configuration) for every option.

## Where this lives in the code

- `lib/feature/account/account_screen.dart`: anonymous readers see a sign-in form (**User ID or Email**, **Log In**). Signed-in readers see `CustomerCenterView(shouldShowCloseButton: false)` from `purchases_ui_flutter`, and a **Log Out** button in the app bar.
- `lib/core/data/purchases.dart`: `PurchasesClient.logIn()`, `logOut()` and `fetchIsAnonymous()`.

## Check it works

1. On Home, tap the account icon.
2. Enter a test user ID, for example `cat-tester-1`, and tap **Log In**. The Customer Center appears in place of the form.
3. Buy a subscription (chapter 5 or 6), then come back to the Account screen. The Customer Center shows your subscription.

Signing in after an anonymous purchase merges that purchase into the signed-in user. See [Testing tips](README.md#testing-tips).
