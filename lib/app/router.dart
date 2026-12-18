import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/home/home_screen.dart';
import '../features/gameplay/game_screen.dart';
import 'bootstrap.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const _Screen(),
        routes: [
          GoRoute(path: 'game', builder: (_, _) => const _Screen(game: true)),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _Screen extends ConsumerWidget {
  final bool game;
  const _Screen({this.game = false});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(startupProvider)
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, _) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () {
                ref.invalidate(libraryProvider);
                ref.invalidate(startupProvider);
              },
              child: const Text('Could not load bag · Retry'),
            ),
          ),
        ),
        data: (data) => game
            ? GameScreen(
                data.level,
                ref.watch(libraryProvider).requireValue.saves,
              )
            : HomeScreen(data),
      );
}
