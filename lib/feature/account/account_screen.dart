import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../../core/data/purchases.dart';
import '../../core/designsystem/components/status_views.dart';
import '../../core/designsystem/theme.dart';
import '../../core/model/errors.dart';

/// Anonymous users sign in here; identified users get the RevenueCat Customer
/// Center.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _userId = TextEditingController();
  bool? _isAnonymous;
  bool _busy = false;

  PurchasesClient get _purchases => ref.read(purchasesProvider);

  @override
  void initState() {
    super.initState();
    if (!_purchases.isConfigured) return;
    _purchases.fetchIsAnonymous().then(
      (isAnonymous) {
        if (mounted) setState(() => _isAnonymous = isAnonymous);
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() => _isAnonymous = true);
        unawaited(
          showCatAlert(
            context,
            title: 'Something went wrong',
            message: errorMessage(error),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _userId.dispose();
    super.dispose();
  }

  Future<void> _logIn() async {
    final userId = _userId.text.trim();
    if (userId.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      await _purchases.logIn(userId);
      final isAnonymous = await _purchases.fetchIsAnonymous();
      if (!mounted) return;
      _userId.clear();
      setState(() => _isAnonymous = isAnonymous);
    } catch (error) {
      debugPrint('Login failed: $error');
      if (mounted) {
        // Not awaited, so the spinner stops behind the alert.
        unawaited(
          showCatAlert(
            context,
            title: 'Login failed. Please try again.',
            message: errorMessage(error),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logOut() async {
    setState(() => _busy = true);
    try {
      await _purchases.logOut();
      final isAnonymous = await _purchases.fetchIsAnonymous();
      if (mounted) setState(() => _isAnonymous = isAnonymous);
    } catch (error) {
      debugPrint('Logout failed: $error');
      if (mounted) {
        // Not awaited, so the spinner stops behind the alert.
        unawaited(
          showCatAlert(
            context,
            title: 'Logout failed. Please try again.',
            message: errorMessage(error),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final identified = _isAnonymous == false;
    return Scaffold(
      appBar: AppBar(
        title: Text(identified ? 'Account' : 'Sign In'),
        actions: [
          // Hidden while a login or logout is in flight, so a second tap
          // cannot start another one.
          if (identified && !_busy)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Log Out',
              onPressed: () => unawaited(_logOut()),
            ),
        ],
      ),
      body: _body(context, identified: identified),
    );
  }

  Widget _body(BuildContext context, {required bool identified}) {
    if (!_purchases.isConfigured) {
      return MessageView(
        title: 'RevenueCat is not configured',
        message: missingApiKeyMessage,
      );
    }
    if (_busy || _isAnonymous == null) return const CatProgress();
    if (identified) {
      // Pushed on the stack, which already has a back button.
      return CustomerCenterView(
        shouldShowCloseButton: false,
        onDismiss: () {
          if (mounted) context.pop();
        },
      );
    }

    final colors = context.catColors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sign in to sync your subscription across devices.',
              style: TextStyle(color: colors.black, fontSize: 16),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _userId,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.emailAddress,
              onSubmitted: (_) => unawaited(_logIn()),
              style: TextStyle(color: colors.black, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'User ID or Email',
                hintStyle: TextStyle(color: colors.white56),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colors.white56),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: colors.white56),
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _userId,
              builder: (context, value, _) => PrimaryButton(
                label: 'Log In',
                onPressed: value.text.trim().isEmpty
                    ? null
                    : () => unawaited(_logIn()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
