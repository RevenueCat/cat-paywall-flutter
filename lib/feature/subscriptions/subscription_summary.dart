import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../core/model/article_access.dart';

@immutable
final class SubscriptionSummary {
  const SubscriptionSummary({
    required this.isPremium,
    required this.nextBillingDate,
    required this.productIdentifier,
    required this.activeSubscriptions,
    required this.memberSince,
    required this.userId,
  });

  final bool isPremium;

  /// Formatted expiration of the premium entitlement, or null when there is
  /// none.
  final String? nextBillingDate;
  final String? productIdentifier;
  final List<String> activeSubscriptions;
  final String memberSince;
  final String userId;

  @override
  bool operator ==(Object other) =>
      other is SubscriptionSummary &&
      other.isPremium == isPremium &&
      other.nextBillingDate == nextBillingDate &&
      other.productIdentifier == productIdentifier &&
      listEquals(other.activeSubscriptions, activeSubscriptions) &&
      other.memberSince == memberSince &&
      other.userId == userId;

  @override
  int get hashCode => Object.hash(
    isPremium,
    nextBillingDate,
    productIdentifier,
    Object.hashAll(activeSubscriptions),
    memberSince,
    userId,
  );

  @override
  String toString() =>
      'SubscriptionSummary(isPremium: $isPremium, nextBillingDate: '
      '$nextBillingDate, productIdentifier: $productIdentifier, '
      'activeSubscriptions: $activeSubscriptions, memberSince: $memberSince, '
      'userId: $userId)';
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// `MMM dd, yyyy` in the device's time zone, as the Compose sample shows
/// dates. Null or unparseable dates become N/A.
String formatDate(String? iso) {
  if (iso == null || iso.isEmpty) return 'N/A';
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return 'N/A';
  final date = parsed.toLocal();
  final day = date.day.toString().padLeft(2, '0');
  return '${_months[date.month - 1]} $day, ${date.year}';
}

SubscriptionSummary summarizeSubscription(CustomerInfo customerInfo) {
  final premium = customerInfo.entitlements.active[entitlementPremium];
  final isPremium = premium?.isActive ?? false;
  final expirationDate = premium?.expirationDate;
  return SubscriptionSummary(
    isPremium: isPremium,
    nextBillingDate: isPremium && expirationDate != null
        ? formatDate(expirationDate)
        : null,
    productIdentifier: isPremium ? premium?.productIdentifier : null,
    activeSubscriptions: List.unmodifiable(
      [...customerInfo.activeSubscriptions]..sort(),
    ),
    memberSince: formatDate(customerInfo.firstSeen),
    userId: customerInfo.originalAppUserId,
  );
}
