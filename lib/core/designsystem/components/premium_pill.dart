import 'package:flutter/material.dart';

import '../theme.dart';

class PremiumPill extends StatelessWidget {
  const PremiumPill({super.key, required this.locked});

  final bool locked;

  @override
  Widget build(BuildContext context) => Semantics(
    label: locked ? 'Premium, locked' : 'Premium',
    excludeSemantics: true,
    child: DecoratedBox(
      decoration: const ShapeDecoration(
        color: FixedColors.scrim,
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (locked) ...[
              const Icon(
                Icons.lock,
                size: 12,
                color: FixedColors.absoluteWhite,
              ),
              const SizedBox(width: 4),
            ],
            const Flexible(
              child: Text(
                'Premium',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: FixedColors.absoluteWhite,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
