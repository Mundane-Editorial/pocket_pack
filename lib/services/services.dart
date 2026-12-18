import 'package:shared_preferences/shared_preferences.dart';

abstract interface class Settings {
  Future<bool> soundEnabled();
  Future<void> setSound(bool enabled);
}

class LocalSettings implements Settings {
  final _store = SharedPreferencesAsync();
  @override
  Future<bool> soundEnabled() async => await _store.getBool('sound') ?? true;
  @override
  Future<void> setSound(bool enabled) => _store.setBool('sound', enabled);
}

// Ports only. Do not initialize optional services during offline startup.
abstract interface class AudioService {
  Future<void> playEffect(String asset);
}

abstract interface class HapticService {
  Future<void> selection();
}

abstract interface class AdsService {
  Future<bool> showRewarded();
}

abstract interface class AnalyticsService {
  void record(String event);
}

abstract interface class ConsentService {
  Future<bool> canRequestAds();
}
