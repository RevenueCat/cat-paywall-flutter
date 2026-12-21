import 'package:flutter/material.dart';

import '../theme.dart';

class CatProgress extends StatelessWidget {
  const CatProgress({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(color: context.catColors.primary),
  );
}

/// Centered title and message, used for empty and error states.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.catColors;
    final message = this.message;
    final actionLabel = this.actionLabel;
    final secondaryActionLabel = this.secondaryActionLabel;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (message != null && message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.white70, fontSize: 14),
                ),
              ),
            if (actionLabel != null && onAction != null)
              PrimaryButton(label: actionLabel, onPressed: onAction),
            if (secondaryActionLabel != null && onSecondaryAction != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextButton(
                  onPressed: onSecondaryAction,
                  child: Text(
                    secondaryActionLabel,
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

/// A rounded primary-colored button. A null [onPressed] disables it.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final primary = context.catColors.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          disabledBackgroundColor: primary.withValues(alpha: 0.4),
          foregroundColor: FixedColors.absoluteWhite,
          disabledForegroundColor: FixedColors.absoluteWhite,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Persistent notice for a missing RevenueCat API key, so a blank paywall is
/// never a mystery.
class ConfigurationBanner extends StatelessWidget {
  const ConfigurationBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: FixedColors.error,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Text(
      message,
      style: const TextStyle(
        color: FixedColors.absoluteWhite,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// A one-button alert, like React Native's `Alert.alert`. Completes once it is
/// dismissed.
Future<void> showCatAlert(
  BuildContext context, {
  required String title,
  String? message,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: message == null ? null : Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('OK'),
      ),
    ],
  ),
);
