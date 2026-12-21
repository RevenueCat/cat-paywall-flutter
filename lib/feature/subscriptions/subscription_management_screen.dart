import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../core/data/entitlement_provider.dart';
import '../../core/data/purchases.dart';
import '../../core/designsystem/components/status_views.dart';
import '../../core/designsystem/theme.dart';
import '../../core/model/errors.dart';
import '../../core/navigation/routes.dart';
import 'subscription_summary.dart';

class SubscriptionManagementScreen extends ConsumerStatefulWidget {
  const SubscriptionManagementScreen({super.key});

  @override
  ConsumerState<SubscriptionManagementScreen> createState() =>
      _SubscriptionManagementScreenState();
}

class _SubscriptionManagementScreenState
    extends ConsumerState<SubscriptionManagementScreen> {
  Offering? _offering;
  String? _offeringError;

  @override
  void initState() {
    super.initState();
    _loadOffering();
  }

  void _loadOffering() {
    ref
        .read(purchasesProvider)
        .fetchCurrentOffering()
        .then(
          (offering) {
            if (mounted) setState(() => _offering = offering);
          },
          onError: (Object error) {
            if (mounted) setState(() => _offeringError = errorMessage(error));
          },
        );
  }

  void _retryLoadOffering() {
    setState(() => _offeringError = null);
    _loadOffering();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Manage Subscription')),
    body: _body(context),
  );

  Widget _body(BuildContext context) {
    if (!ref.watch(purchasesProvider).isConfigured) {
      return MessageView(
        title: 'RevenueCat is not configured',
        message: missingApiKeyMessage,
      );
    }
    final entitlement = ref.watch(entitlementProvider);
    if (!entitlement.isReady) return const CatProgress();
    final customerInfo = entitlement.customerInfo;
    if (customerInfo == null) {
      return MessageView(
        title: 'Failed to load customer information',
        message: entitlement.error,
        actionLabel: 'Retry',
        onAction: () =>
            unawaited(ref.read(entitlementProvider.notifier).refresh()),
      );
    }

    final summary = summarizeSubscription(customerInfo);
    final colors = context.catColors;
    final textStyle = TextStyle(color: colors.black);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        _Heading('Current Plan', color: colors.black),
        _PlanCard(summary: summary, textStyle: textStyle),
        if (summary.isPremium && summary.activeSubscriptions.isNotEmpty)
          _Section(
            title: 'Active Subscriptions',
            color: colors.black,
            children: [
              for (final productId in summary.activeSubscriptions)
                _Card(
                  color: colors.backgroundDark,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 20,
                          color: FixedColors.green,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            productId,
                            style: textStyle.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Status: Active',
                      style: TextStyle(fontSize: 12, color: FixedColors.green),
                    ),
                  ],
                ),
            ],
          ),
        _Section(
          title: summary.isPremium ? 'Switch Plans' : 'Available Plans',
          color: colors.black,
          children: _plans(summary, colors, textStyle),
        ),
        _Section(
          title: 'Subscription History',
          color: colors.black,
          children: [
            _Card(
              color: colors.backgroundDark,
              children: [
                const _Caption('Member since'),
                const SizedBox(height: 2),
                Text(summary.memberSince, style: _valueStyle(textStyle)),
                const SizedBox(height: 12),
                const _Caption('User ID'),
                const SizedBox(height: 2),
                Text(summary.userId, style: _valueStyle(textStyle)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _plans(
    SubscriptionSummary summary,
    CatColors colors,
    TextStyle textStyle,
  ) {
    final offeringError = _offeringError;
    if (offeringError != null) {
      return [
        Semantics(
          button: true,
          child: InkWell(
            onTap: _retryLoadOffering,
            child: Text(
              '$offeringError\nTap to retry',
              style: const TextStyle(fontSize: 14, color: FixedColors.error),
            ),
          ),
        ),
      ];
    }
    final offering = _offering;
    if (offering == null) {
      return const [Padding(padding: EdgeInsets.all(16), child: CatProgress())];
    }
    return [
      for (final package in offering.availablePackages)
        _PackageCard(
          package: package,
          isCurrent:
              summary.isPremium &&
              summary.activeSubscriptions.contains(
                package.storeProduct.identifier,
              ),
          colors: colors,
          textStyle: textStyle,
        ),
    ];
  }

  TextStyle _valueStyle(TextStyle textStyle) =>
      textStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w500);
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.summary, required this.textStyle});

  final SubscriptionSummary summary;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    final productIdentifier = summary.productIdentifier;
    final nextBillingDate = summary.nextBillingDate;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: summary.isPremium
            ? FixedColors.goldTint
            : FixedColors.lightGrayTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            children: [
              if (summary.isPremium) ...[
                const Icon(Icons.star, size: 28, color: FixedColors.gold),
                const SizedBox(width: 8),
              ],
              Text(
                summary.isPremium ? 'Premium Plan' : 'Free Plan',
                style: textStyle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (summary.isPremium) ...[
            const Text(
              'Status: Active',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: FixedColors.green,
              ),
            ),
            if (nextBillingDate != null)
              Text(
                'Next billing date: $nextBillingDate',
                style: textStyle.copyWith(fontSize: 14),
              ),
            _Caption('Product: ${productIdentifier ?? ''}'),
          ] else ...[
            Text(
              'You are currently on the free plan',
              style: textStyle.copyWith(fontSize: 14),
            ),
            const _Caption('Upgrade to unlock all premium features'),
          ],
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.isCurrent,
    required this.colors,
    required this.textStyle,
  });

  final Package package;
  final bool isCurrent;
  final CatColors colors;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    final product = package.storeProduct;
    return _Card(
      color: isCurrent ? FixedColors.greenTint : colors.backgroundDark,
      children: [
        Text(
          product.title.isEmpty ? package.identifier : product.title,
          style: textStyle.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        if (product.description.isNotEmpty) _Caption(product.description),
        const SizedBox(height: 8),
        Text(
          product.priceString,
          style: TextStyle(
            color: colors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        PrimaryButton(
          label: isCurrent ? 'Current Plan' : 'Select Plan',
          onPressed: isCurrent ? null : () => context.push(Routes.paywalls),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.color,
    required this.children,
  });

  final String title;
  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(title, color: color),
        ...children,
      ],
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.color, required this.children});

  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 12, color: FixedColors.gray));
}
