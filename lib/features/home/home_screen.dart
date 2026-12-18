import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/bootstrap.dart';
import '../../core/theme/theme.dart';

class HomeScreen extends ConsumerWidget {
  final HomeData data;
  const HomeScreen(this.data, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          const Icon(Icons.monetization_on, color: Color(0xff985611)),
          Text(' ${data.coins}'),
        ],
      ),
      actions: [
        IconButton(
          tooltip: data.sound ? 'Mute sound' : 'Enable sound',
          icon: Icon(data.sound ? Icons.volume_up : Icons.volume_off),
          onPressed: () async {
            try {
              await ref.read(settingsProvider).setSound(!data.sound);
              if (context.mounted) {
                ref.invalidate(startupProvider);
              }
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not save sound preference'),
                  ),
                );
              }
            }
          },
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: sage,
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: const [
                    BoxShadow(color: forest, offset: Offset(0, 6)),
                  ],
                ),
                child: const Icon(Icons.luggage_rounded, color: ink, size: 86),
              ),
              const SizedBox(height: 28),
              const Text(
                'Pocket Pack',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 38,
                  color: ink,
                ),
              ),
              const Text(
                'S O R T   &   F I T',
                style: TextStyle(color: forest, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 52),
              Text(
                data.level.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.push('/game'),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Open suitcase'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
