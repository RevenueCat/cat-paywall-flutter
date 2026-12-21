# 2. Products and entitlement

## Goal

Create a subscription product and the `premium` entitlement it unlocks. The app checks `premium` for unlimited reading, premium-only articles and bookmarks.

## Steps

### Create the product (Test Store)

1. In the sidebar, open **Product catalog** > **Products** and click **New product**.
2. Under **Choose an App**, pick your Test Store app.
3. Fill in the form:
   - **Identifier**: for example `cat_premium_monthly`.
   - **Product type**: **Auto-renewing subscription**.
   - **Duration**: **Monthly**.
   - A price.
4. Click **Create Product**.

You can't edit a Test Store product's identifier, duration or price after you save it. To change them, create a new product and swap it into the offering.

If your project already has Test Store products (new projects come with some), you can use one of them instead.

**Using the App Store and Google Play instead of steps 1 to 4:** create the subscriptions in App Store Connect and Google Play Console first (see [iOS product setup](https://www.revenuecat.com/docs/getting-started/entitlements/ios-products) and [Google Play product setup](https://www.revenuecat.com/docs/getting-started/entitlements/android-products)). Then click **New product** once per store, pick the store's app, and either import the products or enter each identifier exactly as it appears in the store. Attach both products to `premium` in step 7.

### Create the entitlement

5. Open **Product catalog** > **Entitlements** and click **New entitlement**.
6. Set **Identifier** to `premium`, exactly. The code compares this string. Set **Display Name** to `Premium`, then click **Add**.
7. Open the `premium` entitlement. In **Associated products**, click **Attach**, select your product, and click **Attach**.

Every product a reader can buy in this app must be attached to `premium`. A purchase of an unattached product succeeds but unlocks nothing.

## Where this lives in the code

- `lib/core/model/article_access.dart`: `entitlementPremium = 'premium'` and `dailyFreeArticleLimit = 3`.
- `lib/core/data/purchases.dart`: `hasPremium(customerInfo)` reads `customerInfo.entitlements.active['premium']`.
- `lib/core/data/entitlement_provider.dart`: `EntitlementNotifier` keeps one live `CustomerInfo` with an initial read and the SDK's update listener, and exposes `isPremium`.
- No product identifier appears in the code. The app only sees products through the offering (chapter 3).

## Check it works

1. In the dashboard, open **Product catalog** > **Entitlements** > `premium`. **Associated products** lists your product.
2. You test a purchase in the app after chapter 3.
