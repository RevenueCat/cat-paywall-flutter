import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../designsystem/components/status_views.dart';

/// Shows an alert over whatever screen is on top, for work that finishes
/// without a widget of its own.
void showRootAlert(GoRouter router, {required String title, String? message}) {
  final context = router.routerDelegate.navigatorKey.currentContext;
  if (context == null) {
    debugPrint('$title: $message');
    return;
  }
  unawaited(showCatAlert(context, title: title, message: message));
}
