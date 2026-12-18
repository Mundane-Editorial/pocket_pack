// P1 interaction study. Run with flutter run -t lib/prototype.dart.
import 'package:material_ui/material_ui.dart';

import 'prototype/suitcase.dart';

void main() => runApp(const PocketPreview());

class PocketPreview extends StatefulWidget {
  const PocketPreview({super.key});
  @override
  State<PocketPreview> createState() => _Preview();
}

class _Preview extends State<PocketPreview> {
  String page = 'Loading';
  int coins = 100, level = 1, bonus = 0;
  final stars = <int, int>{};
  final flags = {'Sound': true, 'Haptics': true, 'Reduce motion': false};
  bool peach = false, owned = false, active = false;
  var bag = Bag();
  Bag? saved;
  void go(String name) => setState(() => page = name);
  void start(int id) {
    level = id;
    if (id > 0) {
      bag = Bag();
      active = true;
    } else {
      saved = bag;
      bag = Bag();
    }
    go('Pack');
  }

  void home() {
    if (level > 0) {
      level = campaign;
    }
    if (level <= 0 && saved != null) {
      bag = saved!;
      saved = null;
      level = campaign;
    }
    go('Home');
  }

  int campaign = 1;
  void play(int id) {
    if (id > 0) campaign = id;
    start(id);
  }

  void finish() {
    if (level == 0) {
      home();
      return;
    }
    final score = bag.hinted
        ? 1
        : bag.moves <= 3
        ? 3
        : 2;
    final old = stars[level] ?? 0;
    bonus = level < 0
        ? 75
        : (old == 0 ? 30 : 0) + (score == 3 && old < 3 ? 20 : 0);
    if (score > old) stars[level] = score;
    coins += bonus;
    if (level > 0) active = false;
    go('Packed!');
  }

  Widget action(
    String text,
    IconData icon,
    VoidCallback? tap, {
    bool primary = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        minimumSize: const Size(double.infinity, 54),
        backgroundColor: primary ? forest : Colors.white,
        foregroundColor: primary ? Colors.white : ink,
      ),
      onPressed: tap,
      icon: Icon(icon),
      label: Text(text),
    ),
  );
  Widget link(String label, IconData icon) =>
      action(label, icon, () => go(label));
  Future<bool> confirm(String title, String body, [String? accept]) async {
    return await showDialog<bool>(
          context: nav.currentContext!,
          builder: (c) => AlertDialog(
            title: Text(title),
            content: Text(body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: Text(accept == null ? 'Close' : 'Cancel'),
              ),
              if (accept != null)
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(accept),
                ),
            ],
          ),
        ) ??
        false;
  }

  final nav = GlobalKey<NavigatorState>();
  int chapter = 0;
  Widget hero(IconData icon) => Container(
    margin: const EdgeInsets.symmetric(vertical: 18),
    width: 122,
    height: 102,
    decoration: BoxDecoration(
      color: peach ? apricot : sage,
      borderRadius: BorderRadius.circular(32),
      boxShadow: const [BoxShadow(color: forest, offset: Offset(0, 5))],
    ),
    child: Icon(icon, size: 62, color: ink),
  );
  List<Widget> content() {
    switch (page) {
      case 'Loading':
        return [
          hero(Icons.luggage_rounded),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 450),
            onEnd: () => go('Welcome'),
            builder: (_, value, child) => LinearProgressIndicator(
              value: value,
              semanticsLabel: 'Preparing suitcase',
            ),
          ),
        ];
      case 'Welcome':
        return [
          hero(Icons.luggage_rounded),
          const Text('A place for everything.'),
          const SizedBox(height: 24),
          action('Try packing', Icons.touch_app, () => play(0), primary: true),
          action('Skip tutorial', Icons.skip_next, home),
        ];
      case 'Home':
        return [
          hero(Icons.luggage_rounded),
          Text('SUITCASE   •   ${stars.keys.where((i) => i > 0).length} / 10'),
          action(
            active ? 'Continue' : 'Play level $campaign',
            Icons.play_arrow,
            () => active ? go('Pack') : play(campaign),
            primary: true,
          ),
          link('Chapters', Icons.map_outlined),
          link('Daily puzzle', Icons.today),
          link('Achievements', Icons.emoji_events_outlined),
          link('Shop', Icons.storefront),
          link('Settings', Icons.settings_outlined),
        ];
      case 'Chapters':
        return [
          for (final (i, title) in [
            'Suitcase',
            'Kitchen',
            'Study drawer',
          ].indexed)
            Card(
              child: ListTile(
                leading: Icon([Icons.luggage, Icons.kitchen, Icons.desk][i]),
                title: Text(title),
                subtitle: Text(
                  '${List.generate(10, (j) => i * 10 + j + 1).where(stars.containsKey).length} of 10 packed',
                ),
                trailing: Icon(
                  i == 0 || stars.containsKey(i * 10)
                      ? Icons.expand_more
                      : Icons.lock_outline,
                ),
                onTap: i == 0 || stars.containsKey(i * 10)
                    ? () => setState(() => chapter = i)
                    : null,
              ),
            ),
          Wrap(
            spacing: 6,
            children: [
              for (int i = chapter * 10 + 1; i <= chapter * 10 + 10; i++)
                OutlinedButton(
                  onPressed: i == 1 || stars.containsKey(i - 1)
                      ? () => choose(i)
                      : null,
                  child: Text(
                    i > 1 && !stars.containsKey(i - 1)
                        ? '$i · Locked'
                        : '$i ${'★' * (stars[i] ?? 0)}',
                  ),
                ),
            ],
          ),
        ];
      case 'Daily puzzle':
        return [
          hero(Icons.wb_sunny_outlined),
          Text('Streak · ${stars.containsKey(-1) ? 1 : 0} days'),
          const Text('Resets at midnight · local time'),
          action(
            stars.containsKey(-1) ? 'Packed today' : 'Play for 75 coins',
            Icons.today,
            stars.containsKey(-1) ? null : () => play(-1),
            primary: true,
          ),
        ];
      case 'Achievements':
        return [
          hero(Icons.emoji_events),
          for (final (title, done) in [
            ('First bag', stars.keys.any((i) => i > 0)),
            ('Perfect fit', stars.containsValue(3)),
            ('Daily explorer', stars.containsKey(-1)),
          ])
            ListTile(
              leading: Icon(done ? Icons.check_circle : Icons.lock_outline),
              title: Text(title),
              subtitle: Text(done ? 'Badge unlocked' : 'Locked'),
            ),
        ];
      case 'Shop':
        return [
          hero(Icons.palette),
          const Text('Sunset · preview price 50 coins'),
          const SizedBox(height: 12),
          const CircleAvatar(
            backgroundColor: apricot,
            child: Icon(Icons.luggage, color: ink),
          ),
          action(
            peach
                ? 'Use sage'
                : owned
                ? 'Use sunset'
                : 'Buy sunset',
            Icons.shopping_bag_outlined,
            () async {
              if (!owned) {
                if (!await confirm(
                  'Sunset',
                  'Spend 50 preview coins?',
                  'Buy',
                )) {
                  return;
                }
                coins -= 50;
                owned = true;
              }
              setState(() => peach = !peach);
            },
            primary: true,
          ),
        ];
      case 'Settings':
        return [
          for (final k in flags.keys)
            SwitchListTile(
              title: Text(k),
              value: flags[k]!,
              onChanged: (v) => setState(() => flags[k] = v),
            ),
          action('Replay tutorial', Icons.school, () => play(0)),
          action(
            'Privacy',
            Icons.shield_outlined,
            () => confirm(
              'Preview privacy',
              'Progress lives in memory until you close this demo. No ads, accounts or analytics are connected.',
            ),
          ),
          action(
            'Test recovery',
            Icons.restore,
            () => confirm(
              'Save unavailable',
              'The demo could not read a save. Keep your current session and retry later.',
            ),
          ),
        ];
      case 'Paused':
        return [
          hero(Icons.pause),
          action('Resume', Icons.play_arrow, () => go('Pack'), primary: true),
          action('Restart', Icons.refresh, () async {
            if (await confirm(
              'Restart puzzle?',
              'Clear this layout and start again?',
              'Restart',
            )) {
              bag = Bag();
              go('Pack');
            }
          }),
          action('Home', Icons.home, home),
        ];
      case 'Packed!':
        return [
          hero(Icons.check),
          Text(
            '★' *
                (bag.hinted
                    ? 1
                    : bag.moves <= 3
                    ? 3
                    : 2),
            style: const TextStyle(fontSize: 46, color: forest),
          ),
          Text('+$bonus coins'),
          if (level > 0 && level < 30)
            action(
              'Next level',
              Icons.arrow_forward,
              () => play(level + 1),
              primary: true,
            ),
          if (level > 0) action('Replay', Icons.refresh, () => play(level)),
          action(
            'Bonus · 20 coins',
            Icons.ondemand_video,
            () => confirm(
              'Ad unavailable',
              'Your puzzle reward is safe. Continue offline.',
            ),
          ),
          action('Home', Icons.home, () {
            if (level > 0 && level < 30) campaign = level + 1;
            home();
          }),
        ];
      default:
        return [];
    }
  }

  Future<void> choose(int id) async {
    if (active && id == campaign) {
      go('Pack');
      return;
    }
    if (active &&
        !await confirm(
          'Switch levels?',
          'The current layout will be cleared.',
          'Switch',
        )) {
      return;
    }
    play(id);
  }

  @override
  Widget build(BuildContext context) {
    final root = page == 'Loading' || page == 'Welcome' || page == 'Home';
    return MaterialApp(
      navigatorKey: nav,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: forest),
        scaffoldBackgroundColor: const Color(0xfff6f1e7),
      ),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (page == 'Pack')
                          IconButton(
                            tooltip: 'Pause',
                            onPressed: () => go('Paused'),
                            icon: const Icon(Icons.pause_circle_outline),
                          )
                        else if (!root)
                          IconButton(
                            tooltip: 'Back',
                            onPressed: page == 'Paused'
                                ? () => go('Pack')
                                : home,
                            icon: const Icon(Icons.arrow_back),
                          ),
                        Expanded(
                          child: Text(
                            root
                                ? 'Pocket Pack'
                                : page == 'Pack'
                                ? level == 0
                                      ? 'Practice'
                                      : level < 0
                                      ? 'Daily'
                                      : 'Level $level'
                                : page,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: ink,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.monetization_on,
                          color: Color(0xff9a590b),
                        ),
                        Text(' $coins'),
                      ],
                    ),
                    Expanded(
                      child: page == 'Pack'
                          ? Suitcase(
                              bag: bag,
                              practice: level == 0,
                              accent: peach ? apricot : sage,
                              finish: finish,
                            )
                          : SingleChildScrollView(
                              child: AnimatedSwitcher(
                                duration: Duration(
                                  milliseconds: flags['Reduce motion']!
                                      ? 0
                                      : 200,
                                ),
                                child: Column(
                                  key: ValueKey(page),
                                  children: content(),
                                ),
                              ),
                            ),
                    ),
                    if (page == 'Pack' && level == 0)
                      TextButton(
                        onPressed: home,
                        child: const Text('Skip tutorial'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
