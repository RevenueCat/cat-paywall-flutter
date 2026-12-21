import 'package:cat_articles/core/model/article.dart';
import 'package:flutter_test/flutter_test.dart';

const freeEntry = <String, Object?>{
  'title': 'Cat Titles',
  'content': 'Cat Content',
  'description': 'Cat description',
  'author': 'Cat Author',
  'date': 'Cat Date',
  'cover': 'Cat Cover',
};

void main() {
  group('Article.fromJson', () {
    test('defaults premium to false when the key is absent', () {
      expect(Article.fromJson(freeEntry).premium, isFalse);
    });

    test('decodes premium: true', () {
      expect(Article.fromJson({...freeEntry, 'premium': true}).premium, isTrue);
    });

    test('treats a non-boolean premium value as free', () {
      expect(
        Article.fromJson({...freeEntry, 'premium': 'true'}).premium,
        isFalse,
      );
    });

    test('keeps every field and ignores unknown keys', () {
      expect(
        Article.fromJson({...freeEntry, 'extra': 1}),
        const Article(
          title: 'Cat Titles',
          content: 'Cat Content',
          description: 'Cat description',
          author: 'Cat Author',
          date: 'Cat Date',
          cover: 'Cat Cover',
          premium: false,
        ),
      );
    });

    test('names the missing field', () {
      final withoutAuthor = Map.of(freeEntry)..remove('author');
      expect(
        () => Article.fromJson(withoutAuthor),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            'Article field "author" must be a string',
          ),
        ),
      );
    });
  });

  group('decodeArticles', () {
    test('decodes a feed in order', () {
      final articles = decodeArticles([
        freeEntry,
        {...freeEntry, 'title': 'Second', 'premium': true},
      ]);
      expect(
        [for (final article in articles) (article.title, article.premium)],
        [('Cat Titles', false), ('Second', true)],
      );
    });

    test('rejects a payload that is not an array', () {
      expect(
        () => decodeArticles({'articles': <Object?>[]}),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('JSON array'),
          ),
        ),
      );
    });
  });
}
