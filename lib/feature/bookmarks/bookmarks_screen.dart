import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/articles_provider.dart';
import '../../core/data/bookmarks_provider.dart';
import '../../core/data/entitlement_provider.dart';
import '../../core/designsystem/components/article_card.dart';
import '../../core/designsystem/components/article_grid.dart';
import '../../core/designsystem/components/status_views.dart';
import '../../core/model/article.dart';
import '../../core/model/article_access.dart';
import '../../core/model/errors.dart';
import '../../core/navigation/routes.dart';
import '../paywalls/premium_article_paywall.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(articlesProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    final isPremium = ref.watch(
      entitlementProvider.select((state) => state.isPremium),
    );

    // Bookmarks skip the daily quota; premium-only articles still need the
    // entitlement.
    void onTap(Article article) {
      if (requiresPremiumPaywall(article, isEntitled: isPremium)) {
        unawaited(ref.read(premiumArticlePaywallProvider).open(article));
      } else {
        unawaited(context.push<void>(Routes.article, extra: article));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: articles.when(
        skipLoadingOnRefresh: false,
        loading: () => const MessageView(title: 'Loading bookmarks...'),
        error: (error, _) => MessageView(
          title: 'Couldn’t load articles',
          message: errorMessage(error),
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(articlesProvider),
        ),
        data: (articles) {
          final bookmarked = articles
              .where((article) => bookmarks.contains(article.title))
              .toList(growable: false);
          if (bookmarked.isEmpty) {
            return const MessageView(
              title: 'No bookmarks yet',
              message: 'Bookmark your favourite articles to read them later.',
            );
          }
          return ArticleGrid(
            articles: bookmarked,
            itemBuilder: (article) => ArticleCard(
              article: article,
              locked: !isPremium,
              onTap: () => onTap(article),
            ),
          );
        },
      ),
    );
  }
}
