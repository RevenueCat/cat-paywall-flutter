import 'package:flutter/foundation.dart';

/// One entry of the article feed.
@immutable
final class Article {
  const Article({
    required this.title,
    required this.content,
    required this.description,
    required this.author,
    required this.date,
    required this.cover,
    required this.premium,
  });

  /// Decodes one feed entry. `premium` is absent from the payload for free
  /// articles, so it must default to false.
  factory Article.fromJson(Object? json) {
    if (json is! Map<String, Object?>) {
      throw FormatException('Expected an article object, got $json');
    }
    return Article(
      title: _requireString(json, 'title'),
      content: _requireString(json, 'content'),
      description: _requireString(json, 'description'),
      author: _requireString(json, 'author'),
      date: _requireString(json, 'date'),
      cover: _requireString(json, 'cover'),
      premium: json['premium'] == true,
    );
  }

  /// Identity: bookmarks, read tracking and list keys all key off the title.
  final String title;
  final String content;
  final String description;
  final String author;
  final String date;
  final String cover;
  final bool premium;

  @override
  bool operator ==(Object other) =>
      other is Article &&
      other.title == title &&
      other.content == content &&
      other.description == description &&
      other.author == author &&
      other.date == date &&
      other.cover == cover &&
      other.premium == premium;

  @override
  int get hashCode =>
      Object.hash(title, content, description, author, date, cover, premium);

  @override
  String toString() => 'Article($title, premium: $premium)';
}

List<Article> decodeArticles(Object? json) {
  if (json is! List<Object?>) {
    throw const FormatException(
      'Expected the articles feed to be a JSON array',
    );
  }
  return List.unmodifiable(json.map(Article.fromJson));
}

String _requireString(Map<String, Object?> entry, String key) {
  final value = entry[key];
  if (value is! String) {
    throw FormatException('Article field "$key" must be a string');
  }
  return value;
}
