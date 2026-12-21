import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../model/errors.dart';
import 'purchases.dart';

@immutable
final class EntitlementState {
  const EntitlementState({
    this.customerInfo,
    required this.isReady,
    this.error,
  });

  final CustomerInfo? customerInfo;

  /// False until the first CustomerInfo arrives (or fails), so callers can
  /// avoid acting on a guess.
  final bool isReady;
  final String? error;

  bool get isPremium => hasPremium(customerInfo);
}

/// One live source of truth for the `premium` entitlement: an initial read
/// plus the SDK's CustomerInfo listener, so every screen updates after a
/// purchase, restore, login or logout.
class EntitlementNotifier extends Notifier<EntitlementState> {
  @override
  EntitlementState build() {
    final purchases = ref.watch(purchasesProvider);
    if (!purchases.isConfigured) return const EntitlementState(isReady: true);

    // A listener update is always at least as new as the initial read, so the
    // read must not overwrite one that already arrived.
    var updated = false;
    // The SDK calls a new listener right away when it already has a
    // CustomerInfo, which is still inside build(), before state exists.
    var building = true;
    EntitlementState? initial;
    void listener(CustomerInfo info) {
      updated = true;
      final next = EntitlementState(customerInfo: info, isReady: true);
      if (building) {
        initial = next;
      } else if (ref.mounted) {
        state = next;
      }
    }

    Purchases.addCustomerInfoUpdateListener(listener);
    ref.onDispose(() => Purchases.removeCustomerInfoUpdateListener(listener));
    purchases.fetchCustomerInfo().then(
      (info) {
        if (!updated) listener(info);
      },
      onError: (Object error) {
        if (updated || !ref.mounted) return;
        state = EntitlementState(isReady: true, error: errorMessage(error));
      },
    );
    building = false;
    return initial ?? const EntitlementState(isReady: false);
  }

  Future<void> refresh() async {
    final purchases = ref.read(purchasesProvider);
    if (!purchases.isConfigured) return;
    try {
      final info = await purchases.fetchCustomerInfo();
      if (ref.mounted) {
        state = EntitlementState(customerInfo: info, isReady: true);
      }
    } catch (error) {
      if (ref.mounted) {
        state = EntitlementState(
          customerInfo: state.customerInfo,
          isReady: true,
          error: errorMessage(error),
        );
      }
    }
  }
}

final entitlementProvider =
    NotifierProvider<EntitlementNotifier, EntitlementState>(
      EntitlementNotifier.new,
    );
