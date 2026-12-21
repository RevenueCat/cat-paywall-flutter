import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/articles_provider.dart';
import '../../core/data/bookmarks_provider.dart';
import '../../core/data/entitlement_provider.dart';
import '../../core/data/purchases.dart';
import '../../core/data/reading_tracker_provider.dart';
import '../../core/designsystem/components/article_card.dart';
import '../../core/designsystem/components/article_grid.dart';
import '../../core/designsystem/components/quota_banner.dart';
import '../../core/designsystem/components/status_views.dart';
import '../../core/model/article.dart';
import '../../core/model/article_access.dart';
import '../../core/model/errors.dart';
import '../../core/navigation/routes.dart';
import '../paywalls/checkpoints.dart';
import '../paywalls/premium_article_paywall.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(articlesProvider);
    final entitlement = ref.watch(entitlementProvider);
    final todayReadCount = ref.watch(
      readingTrackerProvider.select((state) => state.todayReadCount),
    );
    final bookmarks = ref.watch(bookmarksProvider);
    final isConfigured = ref.watch(purchasesProvider).isConfigured;

    void onArticleTap(Article article) {
      final route = resolveHomeArticleRoute(
        article,
        isEntitled: entitlement.isPremium,
        todayReadCount: todayReadCount,
      );
      switch (route) {
        case PremiumPaywallRoute():
          unawaited(ref.read(premiumArticlePaywallProvider).open(article));
        case CheckpointRoute(:final dailyLimitReached):
          ref
              .read(checkpointsProvider)
              .openArticle(article, dailyLimitReached: dailyLimitReached);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cat Articles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            tooltip: 'Bookmarks',
            onPressed: () => context.push(Routes.bookmarks),
          ),
          IconButton(
            icon: const Icon(Icons.credit_card),
            tooltip: 'Subscriptions',
            onPressed: () => context.push(Routes.subscriptions),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Account',
            onPressed: () => context.push(Routes.account),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!isConfigured) ConfigurationBanner(message: missingApiKeyMessage),
          if (entitlement.isReady && !entitlement.isPremium)
            QuotaBanner(count: todayReadCount),
          Expanded(
            child: articles.when(
              skipLoadingOnRefresh: false,
              loading: () => const CatProgress(),
              error: (error, _) => MessageView(
                title: 'Couldn’t load articles',
                message: errorMessage(error),
                actionLabel: 'Retry',
                onAction: () => ref.invalidate(articlesProvider),
              ),
              data: (articles) => ArticleGrid(
                articles: articles,
                itemBuilder: (article) => ArticleCard(
                  article: article,
                  locked: !entitlement.isPremium,
                  bookmarked: bookmarks.contains(article.title),
                  onTap: () => onArticleTap(article),
                  onToggleBookmark: () => ref
                      .read(checkpointsProvider)
                      .toggleBookmark(article.title),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
