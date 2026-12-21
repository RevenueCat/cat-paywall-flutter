import 'package:flutter/material.dart';

import '../../model/article.dart';

/// Two columns of fixed-height cards, so a lone last item keeps its size.
class ArticleGrid extends StatelessWidget {
  const ArticleGrid({
    super.key,
    required this.articles,
    required this.itemBuilder,
  });

  final List<Article> articles;
  final Widget Function(Article article) itemBuilder;

  @override
  Widget build(BuildContext context) => GridView.builder(
    padding: const EdgeInsets.all(6),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      // A 300pt card plus the cell's 8pt padding on both sides.
      mainAxisExtent: 316,
    ),
    itemCount: articles.length,
    itemBuilder: (context, index) => KeyedSubtree(
      key: ValueKey(articles[index].title),
      child: itemBuilder(articles[index]),
    ),
  );
}
