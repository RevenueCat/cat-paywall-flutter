import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../../core/data/bookmarks_provider.dart';
import '../../core/data/purchases.dart';
import '../../core/model/article.dart';
import '../../core/model/article_access.dart';
import '../../core/model/checkpoints.dart';
import '../../core/model/errors.dart';
import '../../core/navigation/root_alert.dart';
import '../../core/navigation/routes.dart';

/// The sample's two checkpoints, shared by Home and the article screen.
///
/// App-scoped rather than owned by a screen: a continuation can run after the
/// screen that started it is gone, and both continuations stay correct when
/// they run late. That is also why the unregister function
/// [RevenueCatUI.checkpoint] returns is not kept: unregistering when the
/// article screen closes would drop a bookmark bought just before leaving it.
/// A call that never passes keeps a small entry in the SDK's Dart handler.
class Checkpoints {
  Checkpoints(this._ref);

  final Ref _ref;

  /// `article_opened`: opens [article] once the reader may continue.
  void openArticle(Article article, {required bool dailyLimitReached}) {
    _start(
      checkpointArticleOpened,
      (_) {
        final router = _ref.read(routerProvider);
        // A double tap passes twice; only the pass that still finds Home on
        // top pushes.
        if (isHomeOnTop(router)) {
          unawaited(router.push<void>(Routes.article, extra: article));
        }
      },
      params: CheckpointParams(
        customVariables: {
          dailyLimitReachedVariable: CustomVariableValue.boolean(
            dailyLimitReached,
          ),
        },
      ),
    );
  }

  /// `bookmark_tapped`: sets the bookmark to the tapped state if `premium` is
  /// active afterwards.
  void toggleBookmark(String title) {
    // The target is fixed at tap time, so two passes of a double tap cannot
    // cancel out.
    final bookmarked = !_ref.read(bookmarksProvider).contains(title);
    _start(checkpointBookmarkTapped, (result) {
      // Bookmarks stay premium-only even when the dashboard serves a soft
      // paywall or no rule.
      if (result.hasEntitlement(entitlementPremium)) {
        unawaited(
          _ref
              .read(bookmarksProvider.notifier)
              .setBookmarked(title, bookmarked),
        );
      }
    });
  }

  /// Starts a checkpoint with the SDK's default presenters. Targeting rules
  /// decide which Flow, if any, shows first. Without a matching rule
  /// [onPassed] runs right away, once per call; backing out of a hard paywall
  /// or an SDK error never calls it.
  void _start(
    String identifier,
    CheckpointPassed onPassed, {
    CheckpointParams params = const CheckpointParams(),
  }) {
    try {
      _ref.read(purchasesProvider).assertConfigured();
      RevenueCatUI.checkpoint(identifier, onPassed, params: params);
    } catch (error) {
      // Nothing was shown: no API key, or a platform without checkpoints.
      showRootAlert(
        _ref.read(routerProvider),
        title: 'Checkpoint unavailable',
        message: errorMessage(error),
      );
    }
  }
}

final checkpointsProvider = Provider<Checkpoints>(Checkpoints.new);
