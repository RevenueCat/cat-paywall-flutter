import 'dart:convert';

import 'package:cat_articles/core/network/articles_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('pins the gist revision that carries the premium flag', () {
    expect(
      articlesUrl,
      contains('/raw/1376ef30281e9c9c0322c88281ea09d572b892a4/articles.json'),
    );
  });

  test('fetches and decodes the feed', () async {
    final requested = <Uri>[];
    final client = MockClient((request) async {
      requested.add(request.url);
      // No charset in the header, like a raw gist response can be.
      return http.Response.bytes(
        utf8.encode(
          jsonEncode([
            {
              'title': 'Café ☕',
              'content': 'c',
              'description': 'd',
              'author': 'x',
              'date': '2026-11-30',
              'cover': 'u',
              'premium': true,
            },
          ]),
        ),
        200,
      );
    });

    final articles = await fetchArticles(client);

    expect(requested, [Uri.parse(articlesUrl)]);
    expect(articles, hasLength(1));
    expect(articles.single.premium, isTrue);
    expect(articles.single.title, 'Café ☕');
  });

  test('reports the HTTP status on failure', () async {
    final client = MockClient((request) async => http.Response('', 503));
    expect(
      () => fetchArticles(client),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          contains('HTTP 503'),
        ),
      ),
    );
  });
}
