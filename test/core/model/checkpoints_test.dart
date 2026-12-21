import 'package:cat_articles/core/model/checkpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Targeting rules match these names exactly, across every sample.
  test('uses the names the dashboard rules are keyed by', () {
    expect(checkpointArticleOpened, 'article_opened');
    expect(checkpointBookmarkTapped, 'bookmark_tapped');
    expect(dailyLimitReachedVariable, 'daily_limit_reached');
  });
}
