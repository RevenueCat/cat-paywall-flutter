import 'package:cat_articles/core/model/article.dart';
import 'package:cat_articles/core/model/article_access.dart';
import 'package:flutter_test/flutter_test.dart';

const free = Article(
  title: 'Cat Titles',
  content: 'Cat Content',
  description: 'Cat description',
  author: 'Cat Author',
  date: 'Cat Date',
  cover: 'Cat Cover',
  premium: false,
);
const premium = Article(
  title: 'Cat Titles',
  content: 'Cat Content',
  description: 'Cat description',
  author: 'Cat Author',
  date: 'Cat Date',
  cover: 'Cat Cover',
  premium: true,
);

const paywall = PremiumPaywallRoute();
const underLimit = CheckpointRoute(dailyLimitReached: false);
const atLimit = CheckpointRoute(dailyLimitReached: true);

void main() {
  group('resolveHomeArticleRoute', () {
    final cases = <(String, Article, bool, int, HomeArticleRoute)>[
      ('entitled reader, free article past the limit', free, true, 5, atLimit),
      ('entitled reader, free article at the limit', free, true, 3, atLimit),
      (
        'premium article without the entitlement shows the paywall',
        premium,
        false,
        1,
        paywall,
      ),
      ('free article at the limit', free, false, 3, atLimit),
      ('free article over the limit', free, false, 4, atLimit),
      ('free article under the limit', free, false, 2, underLimit),
      (
        'premium article with the entitlement at the limit',
        premium,
        true,
        3,
        atLimit,
      ),
      (
        'premium article with the entitlement under the limit',
        premium,
        true,
        0,
        underLimit,
      ),
      ('premium wins over an unused quota', premium, false, 0, paywall),
      ('premium wins over an exhausted quota', premium, false, 3, paywall),
    ];

    for (final (name, article, isEntitled, count, expected) in cases) {
      test(name, () {
        expect(
          resolveHomeArticleRoute(
            article,
            isEntitled: isEntitled,
            todayReadCount: count,
          ),
          expected,
        );
      });
    }
  });

  test('uses the sibling samples constants', () {
    expect(dailyFreeArticleLimit, 3);
    expect(entitlementPremium, 'premium');
  });

  group('requiresPremiumPaywall', () {
    final cases = <(String, Article, bool, bool)>[
      ('premium article without the entitlement', premium, false, true),
      ('premium article with the entitlement', premium, true, false),
      ('free article without the entitlement', free, false, false),
      ('free article with the entitlement', free, true, false),
    ];
    for (final (name, article, isEntitled, expected) in cases) {
      test(name, () {
        expect(
          requiresPremiumPaywall(article, isEntitled: isEntitled),
          expected,
        );
      });
    }
  });

  group('isDailyLimitReached', () {
    final cases = <(String, int, bool)>[
      ('below the limit', 2, false),
      ('at the limit', 3, true),
      ('above the limit', 4, true),
      ('before any read', 0, false),
    ];
    for (final (name, count, expected) in cases) {
      test(name, () => expect(isDailyLimitReached(count), expected));
    }

    test('honours a custom limit', () {
      expect(isDailyLimitReached(4, 5), isFalse);
      expect(isDailyLimitReached(5, 5), isTrue);
    });
  });
}
