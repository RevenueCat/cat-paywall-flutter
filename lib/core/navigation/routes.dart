import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Mirrors the sibling samples' routes. The whole Article travels with the
/// article route as `extra`.
abstract final class Routes {
  static const home = '/';
  static const article = '/article';
  static const paywalls = '/paywalls';
  static const account = '/account';
  static const subscriptions = '/subscriptions';
  static const bookmarks = '/bookmarks';
}

/// The app's router, overridden in `main()`. Exposed as a provider so that
/// work finishing after its screen is gone, such as a checkpoint
/// continuation, can still navigate.
final routerProvider = Provider<GoRouter>(
  (ref) => throw UnimplementedError('Override routerProvider in main()'),
);

/// Whether Home is the top of the stack. GoRouter updates its configuration
/// synchronously on push, before the next frame builds the new page.
bool isHomeOnTop(GoRouter router) =>
    router.routerDelegate.currentConfiguration.lastOrNull?.matchedLocation ==
    Routes.home;
