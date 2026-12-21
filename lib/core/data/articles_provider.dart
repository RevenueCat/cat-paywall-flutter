import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../model/article.dart';
import '../network/articles_service.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// The article feed. A failed load stays failed until the reader taps Retry,
/// which invalidates this provider.
final articlesProvider = FutureProvider<List<Article>>(
  (ref) => fetchArticles(ref.watch(httpClientProvider)),
  retry: (retryCount, error) => null,
);
