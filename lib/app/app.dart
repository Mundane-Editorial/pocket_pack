import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/theme.dart';
import 'router.dart';

class PocketApp extends ConsumerWidget {
  const PocketApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Pocket Pack',
    debugShowCheckedModeBanner: false,
    theme: pocketTheme,
    routerConfig: ref.watch(routerProvider),
  );
}
