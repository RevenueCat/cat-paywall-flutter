# 8. Checkpoints

## Goal

Let the dashboard decide what happens at two moments in the app, with Targeting by Checkpoint:

- A free reader who has used today's 3 free articles taps another article: show a hard paywall.
- A free reader taps a bookmark: show the same hard paywall.

Readers with `premium` pass straight through both.

## Before you start

- Your project is enrolled in the Targeting by Checkpoint beta, on a Pro or Enterprise plan. When it is, the sidebar shows **Flows and Paywalls** where it used to show **Paywalls**, and the paywall editor lists offerings that already have a paywall under **Paywall attached**. If you still see **Paywalls**, or the offering picker says "No Offering without a paywall available for selection", the project is not enrolled yet: ask your RevenueCat contact to enroll it.
- The Checkpoints docs list `purchases_ui_flutter` 12.5.0 or later, on iOS 15+ or Android API level 24+. This sample pins `12.5.0` for both `purchases_flutter` and `purchases_ui_flutter` in `pubspec.yaml`, with an iOS deployment target of 15.0 and an Android `minSdk` of 24. The checkpoint API is marked experimental in the Flutter SDK; it needs no opt-in in Dart.
- You run the app on iOS or Android. Checkpoints need the native SDKs, so they do not run on other Flutter platforms.
- You finished chapters 1 to 4: the `premium` entitlement, a default offering, and a published paywall.

## What the app sends

| Checkpoint        | When the app calls it                                                                                                                                                                                              | Custom variables                                                   | What runs when the reader passes                                                                                                                                                                                  |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `article_opened`  | Every article tap on Home, except a premium-only article the reader can't open yet. That one keeps the chapter 5 paywall, because Flows served at a Checkpoint never show exit offers. Called for subscribers too. | `daily_limit_reached`: `true` when today's read count is 3 or more | The article opens, if Home is still the current screen.                                                                                                                                                           |
| `bookmark_tapped` | Every bookmark tap, on a Home card and on the article screen. Called for every reader.                                                                                                                             | None                                                               | The bookmark is set to the state the reader tapped for, but only if `premium` is active in the result's `CustomerInfo`. Bookmarks stay a premium feature even if a rule serves a soft paywall or no rule matches. |

The quota threshold of 3 stays in the app. Rules can compare a number variable only with "is" and "is not", so the app sends a boolean and the dashboard decides what to serve.

## Steps

### 1. Let the app register the Checkpoints

A Checkpoint appears in the dashboard the first time the SDK reaches it.

1. Run the app with your API key (`flutter run --dart-define-from-file=env.json`) and a network connection.
2. As a free reader, tap a free article on Home, go back, and tap a bookmark icon. With no rules yet, the article opens and the bookmark tap does nothing.
3. `article_opened` and `bookmark_tapped` now exist in your project, and the **Checkpoints** picker of a new rule lists them.

### 2. Create the custom variable

Rules can only target custom variables that already exist in the project.

1. Open any paywall in the editor from **Flows and Paywalls**.
2. In the left sidebar, open **Screen logic** (the `</>` icon), select the **Variables** tab, and click **Create variable**. The docs call this tab **Paywall logic**.

   ![Screen logic, Variables tab](images/screen-logic-variables.png)

3. In **New custom variable**, set **Type** to **Boolean**, **Name** to `daily_limit_reached`, and **Default value** to `false`. Click **Create**.

   ![New custom variable dialog](images/new-custom-variable.png)

Custom variables belong to the whole project, so you create this one only once.

### 3. Create the hard paywall Flow

Duplicate the paywall instead of changing it. The original stays the offering's default Flow, which the premium-article paywall (chapter 5) and the slide-to-unlock screen (chapter 6) use. Only the Checkpoint rules serve the copy.

1. In **Flows and Paywalls**, find the paywall your default offering uses. Several paywalls can share a name, so check the offering each row shows.
2. Open its three-dot menu and choose **Duplicate to this project**. Name the copy, for example `cat_article_hard_paywalls`, leave **Duplicate offering** unchecked, and click **Duplicate paywall**.
3. In the copy's editor, click an empty area of the paywall screen on the canvas. Clicking a text or a button selects that component instead, and the settings below don't appear.
4. The right panel shows **Paywall properties**. Under **Select an offering**, set **Identifier** to your default offering. It is listed under **Paywall attached**, because the original paywall already uses it. In a project with Checkpoints, the offering is set here, not in the left **Settings** panel.
5. Under **Gating access**, set **Type** to **Hard**. If an **Unlocked by** field appears, make sure `premium` is selected. With a single entitlement in the project, the field is hidden and the paywall is gated on it automatically.

   ![Gating access set to Hard](images/gating-access-hard.png)

6. Click **Publish**.

### 4. Rule for `article_opened`

1. In the sidebar, open **Targeting** and click **New rule**. The editor shows **Targeting rule setup** with three steps, **Checkpoints**, **Audience** and **Flow**, and draws the rule on the canvas. To rename the rule, click the pencil icon next to **New rule**.

   ![A new rule on the canvas](images/rule-start-canvas.png)

2. **Checkpoints**: choose `article_opened`.
3. **Audience**: open it and set **Audience source** to **Custom filters**. Add these two conditions in the same group, so both must match, then click **Apply**:
   - **Active entitlements** **does not contain** `premium`.
   - Click **Add condition**, pick `daily_limit_reached`, **is**, **True**.

   The step then lists both conditions:

   ![Audience step with both conditions](images/rule-audience-summary.png)

4. **Flow**: choose `cat_article_hard_paywalls`. The canvas previews it.

   ![Flow step with the hard paywall](images/rule-flow-make-live.png)

5. The editor keeps your work as a **Draft version**. Click **Make live**. If the Flow were still a draft, this would publish it too.

### 5. Rule for `bookmark_tapped`

1. In **Targeting**, click **New rule**.
2. **Checkpoints**: choose `bookmark_tapped`.
3. **Audience**: **Custom filters** with one condition, **Active entitlements** **does not contain** `premium`. Click **Apply**.
4. **Flow**: choose `cat_article_hard_paywalls`.
5. Click **Make live**.

**Targeting** now lists one live rule under each Checkpoint:

![Both rules live in Targeting](images/targeting-rules-live.png)

### Rule order

Rules at a Checkpoint run top to bottom, and the first match wins. Each Checkpoint has its own order. The two rules above sit on different Checkpoints, so they never compete. If you later add another rule at the same Checkpoint, such as an **All customers** catch-all, keep it below and give it the same **Active entitlements** condition, or subscribers will match it. To reorder, click **Order rules** for that Checkpoint, then **Save order**.

### With no rules

When no live rule matches, nothing is shown and the app continues right away:

- Free articles open past the quota at the tap. From the fourth article of the day, the article screen still shows "Daily limit reached" with a **Join Cat Articles** button instead of the text.
- Bookmark taps do nothing for free readers, because the app re-checks `premium` before it saves a bookmark.

If the SDK has never fetched the rules, for example on a first launch with no network, it shows an error dialog and the app does not continue.

## Where this lives in the code

- `lib/core/model/checkpoints.dart`: `checkpointArticleOpened = 'article_opened'`, `checkpointBookmarkTapped = 'bookmark_tapped'`, `dailyLimitReachedVariable = 'daily_limit_reached'`.
- `lib/core/model/article_access.dart`: `resolveHomeArticleRoute(article, isEntitled: ..., todayReadCount: ...)` picks the premium paywall or the `article_opened` Checkpoint, built from `requiresPremiumPaywall` and `isDailyLimitReached`, with `dailyFreeArticleLimit = 3`.
- `lib/feature/paywalls/checkpoints.dart`: `Checkpoints.openArticle(article, dailyLimitReached: ...)` and `Checkpoints.toggleBookmark(title)`. Both go through `_start()`, which calls `RevenueCatUI.checkpoint(identifier, onPassed, params: params)` and shows a "Checkpoint unavailable" alert when the SDK is not configured or the platform has no checkpoints. Only `openArticle` passes a custom variable, `CustomVariableValue.boolean(dailyLimitReached)`. `toggleBookmark` reads `result.hasEntitlement('premium')` on the `CustomerInfo` the checkpoint returns.
- `Checkpoints` is an app-scoped provider, not screen state, and continues through the router rather than a screen's `BuildContext`. The docs suggest calling the cleanup function `checkpoint()` returns when a screen goes away; this sample does not keep it, because both continuations stay correct when they run late, and dropping them when the article screen closes would lose a bookmark bought just before leaving.
- Call sites: `lib/feature/home/home_screen.dart` and `lib/feature/article/article_screen.dart`.
- Flows use the default presentation, a sheet. The app passes no custom paywall presenter or error dialog factory.

## Check it works

Start as a free reader who has read nothing today: use the full reset in [Testing tips](README.md#testing-tips). Relaunch the app after you make the rules live. If a tap shows a "Checkpoint unavailable" alert, the app has no API key.

1. From Home, read 3 free articles (no **Premium** pill). On the third one, a "You're on a roll!" sheet offers your packages: tap **Maybe later**. The banner on Home switches to the daily limit message.
2. Tap a fourth free article. The hard paywall opens as a sheet.
3. Close it with its close button, a swipe down on iOS, or the back gesture on Android. You stay on Home and the article does not open.
4. Tap the bookmark icon on any card. The same hard paywall opens. Close it. Nothing is bookmarked.
5. Tap the fourth article again and buy in the paywall: tap **Test valid purchase** in the Test Store dialog. The paywall closes and the article opens.
6. Become a free reader again with any reset from Testing tips, then tap a bookmark icon and buy. The paywall closes, the icon fills, and the article is listed on the **Bookmarks** screen.
7. In **Targeting**, open the `article_opened` rule's menu and choose **Make inactive**. Become a free reader again and relaunch the app. Tap free articles until you have read more than 3 today: every one opens, and from the fourth one the article screen shows the "Daily limit reached" block.

If nothing appears at a Checkpoint, check that the rule is live, that the identifiers match exactly, and read the SDK debug log in the `flutter run` console. It says why nothing was shown.
