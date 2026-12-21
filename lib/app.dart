import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/designsystem/theme.dart';
import 'core/navigation/routes.dart';

class CatArticlesApp extends ConsumerWidget {
  const CatArticlesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Cat Articles',
    theme: catTheme(Brightness.light),
    darkTheme: catTheme(Brightness.dark),
    routerConfig: ref.watch(routerProvider),
    debugShowCheckedModeBanner: false,
  );
}
