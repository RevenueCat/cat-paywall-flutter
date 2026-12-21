import 'package:flutter/material.dart';

import '../../model/article_access.dart';
import '../theme.dart';

String quotaBannerText(int count, [int limit = dailyFreeArticleLimit]) =>
    count >= limit
    ? 'Daily limit reached. Subscribe for unlimited access'
    : '$count / $limit free articles read today';

class QuotaBanner extends StatelessWidget {
  const QuotaBanner({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final reached = count >= dailyFreeArticleLimit;
    return Container(
      width: double.infinity,
      color: reached ? FixedColors.limitBackground : FixedColors.primaryTint,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        quotaBannerText(count),
        style: reached
            ? const TextStyle(
                color: FixedColors.limitText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              )
            : TextStyle(color: context.catColors.black, fontSize: 13),
      ),
    );
  }
}
