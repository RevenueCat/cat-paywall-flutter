import 'article.dart';

const entitlementPremium = 'premium';
const dailyFreeArticleLimit = 3;

/// What tapping an article on Home does.
sealed class HomeArticleRoute {
  const HomeArticleRoute();
}

/// The presented premium paywall, with its exit offer.
final class PremiumPaywallRoute extends HomeArticleRoute {
  const PremiumPaywallRoute();

  @override
  bool operator ==(Object other) => other is PremiumPaywallRoute;

  @override
  int get hashCode => (PremiumPaywallRoute).hashCode;

  @override
  String toString() => 'PremiumPaywallRoute()';
}

/// The `article_opened` checkpoint.
final class CheckpointRoute extends HomeArticleRoute {
  const CheckpointRoute({required this.dailyLimitReached});

  final bool dailyLimitReached;

  @override
  bool operator ==(Object other) =>
      other is CheckpointRoute && other.dailyLimitReached == dailyLimitReached;

  @override
  int get hashCode => Object.hash(CheckpointRoute, dailyLimitReached);

  @override
  String toString() => 'CheckpointRoute(dailyLimitReached: $dailyLimitReached)';
}

/// Decides what tapping an article on Home does. A premium-only article
/// without the entitlement keeps the presented premium paywall: Flows served
/// at a checkpoint never show its exit offer. Everything else goes to the
/// `article_opened` checkpoint, and the dashboard decides the rest.
HomeArticleRoute resolveHomeArticleRoute(
  Article article, {
  required bool isEntitled,
  required int todayReadCount,
  int dailyFreeLimit = dailyFreeArticleLimit,
}) {
  if (requiresPremiumPaywall(article, isEntitled: isEntitled)) {
    return const PremiumPaywallRoute();
  }
  return CheckpointRoute(
    dailyLimitReached: isDailyLimitReached(todayReadCount, dailyFreeLimit),
  );
}

/// A premium-only article never opens without the entitlement, whatever the
/// daily quota says.
bool requiresPremiumPaywall(Article article, {required bool isEntitled}) =>
    article.premium && !isEntitled;

/// Whether today's free reads have used up the quota. Sent to the
/// `article_opened` checkpoint.
bool isDailyLimitReached(
  int todayReadCount, [
  int dailyFreeLimit = dailyFreeArticleLimit,
]) => todayReadCount >= dailyFreeLimit;
