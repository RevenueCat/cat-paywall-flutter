import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/article.dart';
import '../model/errors.dart';

/// Pinned to the gist revision that marks three articles as premium.
const articlesUrl =
    'https://gist.githubusercontent.com/skydoves/f3836488f8d4f1bf3e3c239759d92c0d/raw/1376ef30281e9c9c0322c88281ea09d572b892a4/articles.json';

Future<List<Article>> fetchArticles(http.Client client) async {
  final response = await client.get(Uri.parse(articlesUrl));
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw AppException("Couldn't load articles (HTTP ${response.statusCode})");
  }
  // Decoded from bytes: without a charset header, `response.body` falls back
  // to Latin-1 and garbles anything outside ASCII.
  return decodeArticles(jsonDecode(utf8.decode(response.bodyBytes)));
}
