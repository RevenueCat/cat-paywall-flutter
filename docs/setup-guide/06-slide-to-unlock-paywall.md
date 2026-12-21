# 6. Slide-to-unlock paywall

## Goal

Understand the custom paywall screen and choose the package it buys. The screen embeds your dashboard paywall full screen and adds a "Slide to subscribe" control that buys the default offering's first package directly, without a purchase button in the paywall.

## Steps

There is no separate dashboard object for this screen. It reuses the default offering (chapter 3) and its paywall (chapter 4).

1. Open **Product catalog** > **Offerings** and open your default offering.
2. If it has more than one package, click **Edit** and drag the package the slider should buy to the top of the list. The SDK returns packages in this order.
3. Click **Save**.

Exit offers do not apply here, because the paywall is embedded rather than presented.

## Where this lives in the code

- `lib/feature/paywalls/paywalls_screen.dart`: embeds `PaywallView` with the current offering and overlays the slider. It buys `offering.availablePackages.firstOrNull` with `PurchasesClient.purchase()` from `lib/core/data/purchases.dart`, and hides the slider when the offering has no packages. The slider texts are in `_hintTexts`: "Slide to subscribe", "Please wait a second..", "Subscribed" and "Purchase failed".
- `lib/core/designsystem/components/slide_to_unlock.dart`: the slide control, with a spring back when it is released early. Screen readers activate it with a tap instead of the drag.
- `lib/feature/article/article_screen.dart`: the **Join Cat Articles** buttons that open this screen. The Subscriptions screen's **Select Plan** buttons open it too.

## Check it works

Start as a free reader (see [Testing tips](README.md#testing-tips)).

1. Open any free article from Home, scroll to the end, and tap **Join Cat Articles**. The slide-to-unlock screen opens with your paywall behind the slider.
2. Drag **Slide to subscribe** to the end. The Test Store dialog appears.
3. Tap **Test failed purchase**. The slider shows "Purchase failed" and an alert explains the error. Tap **OK** and the slider resets.
4. Slide again and tap **Test valid purchase**. The slider shows "Subscribed", then the screen closes and you are back on the article. Go back to Home: the quota banner is gone.

Once a free reader passes the daily limit, the article screen shows "Daily limit reached" with the same **Join Cat Articles** button.
