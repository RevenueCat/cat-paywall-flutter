import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/bookmarks_provider.dart';
import '../../core/data/entitlement_provider.dart';
import '../../core/data/reading_tracker_provider.dart';
import '../../core/designsystem/components/article_card.dart';
import '../../core/designsystem/components/status_views.dart';
import '../../core/designsystem/theme.dart';
import '../../core/model/article.dart';
import '../../core/model/article_access.dart';
import '../../core/navigation/routes.dart';
import '../paywalls/checkpoints.dart';
import 'promo_sheet.dart';

class ArticleScreen extends ConsumerStatefulWidget {
  const ArticleScreen({super.key, required this.article});

  final Article article;

  @override
  ConsumerState<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends ConsumerState<ArticleScreen> {
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    // Wait for the entitlement so a subscriber's read never counts against a
    // quota they do not have.
    ref.listenManual(
      entitlementProvider,
      (_, entitlement) => _recordRead(entitlement),
      fireImmediately: true,
    );
  }

  void _recordRead(EntitlementState entitlement) {
    if (!entitlement.isReady || _recorded) return;
    _recorded = true;
    if (entitlement.isPremium) return;
    final reading = ref.read(readingTrackerProvider.notifier);
    unawaited(
      reading.recordRead(widget.article.title).then((count) {
        if (count == dailyFreeArticleLimit && mounted) _showPromo();
      }),
    );
  }

  void _showPromo() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        // Sized by its content rather than capped at 9/16 of the screen, so a
        // long package list scrolls instead of overflowing.
        isScrollControlled: true,
        backgroundColor: context.catColors.backgroundDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (context) => const PromoSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final colors = context.catColors;
    final isPremium = ref.watch(
      entitlementProvider.select((state) => state.isPremium),
    );
    final todayReadCount = ref.watch(
      readingTrackerProvider.select((state) => state.todayReadCount),
    );
    final bookmarked = ref.watch(
      bookmarksProvider.select((titles) => titles.contains(article.title)),
    );
    final limitExceeded = !isPremium && todayReadCount > dailyFreeArticleLimit;

    return Scaffold(
      appBar: AppBar(
        title: Text(article.title),
        actions: [
          IconButton(
            icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
            tooltip: bookmarked ? 'Remove bookmark' : 'Add bookmark',
            onPressed: () =>
                ref.read(checkpointsProvider).toggleBookmark(article.title),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CoverImage(url: article.cover, height: 460),
            if (limitExceeded)
              _DailyLimitBlock(colors: colors)
            else ...[
              _ArticleBody(article: article, faded: !isPremium),
              if (!isPremium) _JoinPrompt(colors: colors),
            ],
          ],
        ),
      ),
    );
  }
}

class _ArticleBody extends StatelessWidget {
  const _ArticleBody({required this.article, required this.faded});

  final Article article;

  /// Fades the text out for readers without `premium`.
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final colors = context.catColors;
    final body = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            article.title,
            style: TextStyle(
              color: colors.black,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${article.author}, ${article.date}',
            style: TextStyle(color: colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Text(
            article.content,
            style: TextStyle(
              color: colors.black,
              fontSize: 18,
              height: 26 / 18,
            ),
          ),
        ],
      ),
    );
    if (!faded) return body;
    return Stack(
      children: [
        body,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.background.withValues(alpha: 0),
                    colors.background,
                  ],
                  stops: const [0.45, 1],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _JoinPrompt extends StatelessWidget {
  const _JoinPrompt({required this.colors});

  final CatColors colors;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
    child: Column(
      children: [
        Text(
          'Read best articles from industry leaders by subscribing Cat '
          'Articles 😻',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'This article is available to members only.\nUnlock it to access '
          'exclusive member benefits.',
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.black, fontSize: 16),
        ),
        PrimaryButton(
          label: 'Join Cat Articles',
          onPressed: () => context.push(Routes.paywalls),
        ),
      ],
    ),
  );
}

class _DailyLimitBlock extends StatelessWidget {
  const _DailyLimitBlock({required this.colors});

  final CatColors colors;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
    child: Column(
      children: [
        Text(
          'Daily limit reached',
          style: TextStyle(
            color: colors.black,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "You've used all 3 free articles for today. Subscribe for unlimited "
          'access.',
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.black, fontSize: 16),
        ),
        PrimaryButton(
          label: 'Join Cat Articles',
          onPressed: () => context.push(Routes.paywalls),
        ),
      ],
    ),
  );
}
