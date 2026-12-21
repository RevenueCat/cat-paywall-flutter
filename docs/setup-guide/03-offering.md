# 3. Offering

## Goal

Put the product in an offering and make it the default offering. The app never asks for an offering by identifier: it loads `offerings.current`, which is the default offering unless Targeting serves another one.

## Steps

1. In the sidebar, open **Product catalog** > **Offerings** and click **New offering**.
2. Set **Identifier** to, for example, `default`. You can't change it later. Set **Display Name** to, for example, `Cat Articles`.
3. Click **New Package**:
   - **Identifier**: **Monthly** (the SDK sees it as `$rc_monthly`). The app does not look for a specific package type, so any identifier works.
   - **Description**: for example `Monthly premium`.
   - For your Test Store app, **Select product** and pick the product from chapter 2. With real stores, pick the App Store product and the Google Play product in the same package.
4. Click **Save**.
5. Back on the **Offerings** list, open the three-dot menu on your offering's row and choose **Make Default**. Confirm with **Make default**. If the offering is already the default, the item is disabled.

**Package order matters.** The slide-to-unlock screen (chapter 6) buys the first package. If you add more packages, open the offering, click **Edit**, and drag the one you want first to the top of the list.

## Where this lives in the code

- `lib/core/data/purchases.dart`: `PurchasesClient.fetchCurrentOffering()` returns `offerings.current` from `Purchases.getOfferings()`, or throws "No current offering available".
- Callers: `lib/feature/paywalls/paywalls_screen.dart` (slide-to-unlock screen), `lib/feature/article/promo_sheet.dart` and `lib/feature/subscriptions/subscription_management_screen.dart`.
- `RevenueCatUI.presentPaywall()` in `lib/feature/paywalls/premium_article_paywall.dart` passes no offering, so it shows the current offering too.

## Check it works

1. Relaunch the app.
2. Tap the credit card icon on Home. On the **Manage Subscription** screen, **Available Plans** lists your package and its price.
3. Tap an article that shows the **Premium** pill with a lock. A paywall opens and lists your package. Until you design one in chapter 4, RevenueCat shows its default paywall, which lists every package in the offering.

If you see "No current offering available", no offering is marked as default.
