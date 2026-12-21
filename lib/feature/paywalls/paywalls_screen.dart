import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../../core/data/purchases.dart';
import '../../core/designsystem/components/slide_to_unlock.dart';
import '../../core/designsystem/components/status_views.dart';
import '../../core/model/errors.dart';

const _hintTexts = HintTexts(
  idle: 'Slide to subscribe',
  loading: 'Please wait a second..',
  success: 'Subscribed',
  error: 'Purchase failed',
);

/// How long the success state stays on screen before the paywall closes.
const _successDisplayDuration = Duration(milliseconds: 800);

/// The daily-limit paywall: the server-driven paywall embedded full screen,
/// plus a custom slide-to-subscribe control that buys the current offering's
/// first package directly. Embedded paywalls do not show exit offers;
/// premium-only articles use presentPaywall instead.
class PaywallsScreen extends ConsumerStatefulWidget {
  const PaywallsScreen({super.key});

  @override
  ConsumerState<PaywallsScreen> createState() => _PaywallsScreenState();
}

class _PaywallsScreenState extends ConsumerState<PaywallsScreen> {
  Offering? _offering;
  String? _loadError;
  SlideState _slideState = SlideState.idle;
  bool _closed = false;
  Timer? _closeTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // A pending close must not fire after the screen is gone, or it would pop
  // the screen below.
  @override
  void dispose() {
    _closeTimer?.cancel();
    super.dispose();
  }

  void _load() {
    ref
        .read(purchasesProvider)
        .fetchCurrentOffering()
        .then(
          (offering) {
            if (mounted) setState(() => _offering = offering);
          },
          onError: (Object error) {
            if (mounted) setState(() => _loadError = errorMessage(error));
          },
        );
  }

  void _retryLoad() {
    setState(() => _loadError = null);
    _load();
  }

  // Both the paywall and the slider can finish the flow; only the first one
  // may pop the screen.
  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    context.pop();
  }

  Future<void> _onSlideCompleted(Package package) async {
    setState(() => _slideState = SlideState.loading);
    try {
      await ref.read(purchasesProvider).purchase(package);
      if (!mounted) return;
      setState(() => _slideState = SlideState.success);
      _closeTimer = Timer(_successDisplayDuration, _close);
    } catch (error) {
      if (!mounted) return;
      if (isPurchaseCancelled(error)) {
        setState(() => _slideState = SlideState.idle);
        return;
      }
      setState(() => _slideState = SlideState.error);
      await showCatAlert(
        context,
        title: 'Purchase failed',
        message: errorMessage(error),
      );
      if (mounted) setState(() => _slideState = SlideState.idle);
    }
  }

  @override
  Widget build(BuildContext context) {
    // No app bar sets the status bar here, so it would keep the white text
    // of the red header below, unreadable on a light paywall.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: _content(context),
    );
  }

  Widget _content(BuildContext context) {
    final offering = _offering;
    final loadError = _loadError;
    if (loadError != null) {
      return Scaffold(
        body: SafeArea(
          child: MessageView(
            title: 'No paywall available',
            message: loadError,
            actionLabel: 'Retry',
            onAction: _retryLoad,
            secondaryActionLabel: 'Go back',
            onSecondaryAction: _close,
          ),
        ),
      );
    }
    if (offering == null) return const Scaffold(body: CatProgress());

    final firstPackage = offering.availablePackages.firstOrNull;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: PaywallView(
              offering: offering,
              displayCloseButton: true,
              onDismiss: _close,
              onPurchaseCompleted: (customerInfo, transaction) => _close(),
              onRestoreCompleted: (customerInfo) {
                if (hasPremium(customerInfo)) _close();
              },
            ),
          ),
          if (firstPackage != null)
            Positioned(
              left: 20,
              right: 20,
              bottom: 60 + MediaQuery.paddingOf(context).bottom,
              child: SlideToUnlock(
                state: _slideState,
                hintTexts: _hintTexts,
                onSlideCompleted: () =>
                    unawaited(_onSlideCompleted(firstPackage)),
              ),
            ),
        ],
      ),
    );
  }
}
