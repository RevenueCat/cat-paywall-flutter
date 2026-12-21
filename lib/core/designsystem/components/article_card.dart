import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../model/article.dart';
import '../theme.dart';
import 'premium_pill.dart';

class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.locked,
    required this.onTap,
    this.bookmarked = false,
    this.onToggleBookmark,
  });

  final Article article;

  /// Whether the premium pill shows a lock (the viewer lacks the
  /// entitlement).
  final bool locked;
  final VoidCallback onTap;
  final bool bookmarked;

  /// Null hides the bookmark button.
  final VoidCallback? onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final premiumLabel = article.premium
        ? (locked ? ', Premium, locked' : ', Premium')
        : '';
    final onToggleBookmark = this.onToggleBookmark;
    // The card and the bookmark button are siblings: an accessible parent
    // would swallow the button, leaving it unreachable for VoiceOver and
    // TalkBack.
    return Padding(
      padding: const EdgeInsets.all(8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: ColoredBox(
          color: context.catColors.backgroundLight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                button: true,
                label: '${article.title}$premiumLabel',
                onTap: onTap,
                excludeSemantics: true,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onTap,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CoverImage(url: article.cover),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            width: double.infinity,
                            color: FixedColors.scrim,
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              article.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: FixedColors.absoluteWhite,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (article.premium)
                          // End padding keeps the pill clear of the 48pt
                          // bookmark button.
                          Positioned(
                            top: 12,
                            left: 12,
                            right: 48,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: PremiumPill(locked: locked),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (onToggleBookmark != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    onPressed: onToggleBookmark,
                    tooltip: bookmarked ? 'Remove bookmark' : 'Add bookmark',
                    icon: Icon(
                      bookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: FixedColors.absoluteWhite,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An article cover from the network, cached on disk.
class CoverImage extends StatelessWidget {
  const CoverImage({super.key, required this.url, this.height});

  final String url;
  final double? height;

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    imageUrl: url,
    height: height,
    width: double.infinity,
    fit: BoxFit.cover,
    fadeInDuration: const Duration(milliseconds: 300),
    placeholder: (context, url) => const SizedBox.shrink(),
    errorWidget: (context, url, error) => const SizedBox.shrink(),
  );
}
