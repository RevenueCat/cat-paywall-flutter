import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/designsystem/components/status_views.dart';
import 'core/model/article.dart';
import 'core/navigation/routes.dart';
import 'feature/account/account_screen.dart';
import 'feature/article/article_screen.dart';
import 'feature/bookmarks/bookmarks_screen.dart';
import 'feature/home/home_screen.dart';
import 'feature/paywalls/paywalls_screen.dart';
import 'feature/subscriptions/subscription_management_screen.dart';

/// One flat stack, like the sibling samples: every screen is pushed on top of
/// Home.
GoRouter createRouter() => GoRouter(
  routes: [
    GoRoute(path: Routes.home, builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: Routes.article,
      builder: (context, state) => switch (state.extra) {
        final Article article => ArticleScreen(article: article),
        _ => const _MissingArticleScreen(),
      },
    ),
    GoRoute(
      path: Routes.paywalls,
      builder: (context, state) => const PaywallsScreen(),
    ),
    GoRoute(
      path: Routes.account,
      builder: (context, state) => const AccountScreen(),
    ),
    GoRoute(
      path: Routes.subscriptions,
      builder: (context, state) => const SubscriptionManagementScreen(),
    ),
    GoRoute(
      path: Routes.bookmarks,
      builder: (context, state) => const BookmarksScreen(),
    ),
  ],
);

/// The article travels in memory with the route, so a route rebuilt without
/// it (for example from a link) has nothing to show.
class _MissingArticleScreen extends StatelessWidget {
  const _MissingArticleScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: MessageView(
      title: 'Article not found',
      actionLabel: 'Go back',
      onAction: () => context.go(Routes.home),
    ),
  );
}
