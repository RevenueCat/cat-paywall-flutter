import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../core/data/purchases.dart';
import '../../core/designsystem/components/status_views.dart';
import '../../core/designsystem/theme.dart';
import '../../core/model/errors.dart';

/// Offered once per article screen, right after the reader hits today's free
/// limit.
class PromoSheet extends ConsumerStatefulWidget {
  const PromoSheet({super.key});

  @override
  ConsumerState<PromoSheet> createState() => _PromoSheetState();
}

class _PromoSheetState extends ConsumerState<PromoSheet> {
  Offering? _offering;
  String? _loadError;
  bool _purchasing = false;

  @override
  void initState() {
    super.initState();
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

  Future<void> _purchase(Package package) async {
    setState(() => _purchasing = true);
    try {
      await ref.read(purchasesProvider).purchase(package);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!isPurchaseCancelled(error) && mounted) {
        await showCatAlert(
          context,
          title: 'Purchase failed',
          message: errorMessage(error),
        );
      }
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.catColors;
    final offering = _offering;
    final loadError = _loadError;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "You're on a roll! 🎉",
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.black, fontSize: 24),
            ),
            const SizedBox(height: 8),
            Text(
              "You've read 3 articles today. Unlock unlimited reading with a "
              'subscription.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.white70, fontSize: 14),
            ),
            if (offering != null)
              for (final package in offering.availablePackages)
                PrimaryButton(
                  label:
                      '${package.storeProduct.title} '
                      '(${package.storeProduct.priceString})',
                  onPressed: _purchasing ? null : () => _purchase(package),
                )
            else if (loadError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  loadError,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.white70, fontSize: 14),
                ),
              )
            else
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: CatProgress(),
              ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Maybe later',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
