import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AlacenaSound { click, delete, error, notification, open, popup, success }

/// Centralized, memory-safe audio effect controller for Alacena.
///
/// Manages all 7 bundled effects with per-category and global persistence,
/// 180 ms duplicate suppression, safe active-playback interruption, and
/// fault isolation if a platform audio backend or asset is unavailable.
class SoundEffects {
  SoundEffects({
    AudioPlayer? player,
    DateTime Function()? clock,
  }) : _player = player ?? AudioPlayer(),
       _clock = clock ?? DateTime.now;

  static const _enabledKey = 'sound_effects_enabled';
  static const _volumeKey = 'sound_effects_volume';
  static const _assets = <AlacenaSound, String>{
    AlacenaSound.click: 'sounds/click.mp3',
    AlacenaSound.delete: 'sounds/delete.mp3',
    AlacenaSound.error: 'sounds/error.mp3',
    AlacenaSound.notification: 'sounds/notification.mp3',
    AlacenaSound.open: 'sounds/open-sound.mp3',
    AlacenaSound.popup: 'sounds/pop_up.wav',
    AlacenaSound.success: 'sounds/sucess.mp3',
  };

  /// Canonical asset path table exposed for diagnostics and audit tests.
  static Map<AlacenaSound, String> get assetPaths => Map.unmodifiable(_assets);

  final AudioPlayer _player;
  final DateTime Function() _clock;
  final Map<AlacenaSound, DateTime> _lastPlayed = {};
  bool _enabled = true;
  double _volume = 0.6;
  final Map<AlacenaSound, bool> _soundEnabled = {};
  Future<void>? _initialization;

  bool get enabled => _enabled;
  double get volume => _volume;

  Future<void> initialize() => _initialization ??= _loadPreferences();

  Future<void> _loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    _enabled = preferences.getBool(_enabledKey) ?? true;
    _volume = (preferences.getDouble(_volumeKey) ?? 0.6).clamp(0.0, 1.0);
    for (final sound in _assets.keys) {
      _soundEnabled[sound] =
          preferences.getBool(_soundPreferenceKey(sound)) ?? true;
    }
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
    } catch (_) {}
  }

  static String _soundPreferenceKey(AlacenaSound sound) =>
      'sound_effect_${sound.name}_enabled';

  bool isSoundEnabled(AlacenaSound sound) => _soundEnabled[sound] ?? true;

  /// Enables or disables all sounds globally without altering stored
  /// individual preferences.
  Future<void> setEnabled(bool value) async {
    await initialize();
    _enabled = value;
    if (!value) {
      try {
        if (_player.state == PlayerState.playing) {
          await _player.stop();
        }
      } catch (_) {}
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, value);
  }

  Future<void> setVolume(double value) async {
    await initialize();
    if (value < 0 || value > 1) {
      throw ArgumentError.value(value, 'value', 'Must be between 0 and 1.');
    }
    _volume = value;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_volumeKey, value);
  }

  Future<void> setSoundEnabled(AlacenaSound sound, bool value) async {
    await initialize();
    if (!_assets.containsKey(sound)) {
      throw ArgumentError.value(sound, 'sound', 'Unknown sound effect.');
    }
    _soundEnabled[sound] = value;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_soundPreferenceKey(sound), value);
  }

  Future<void> play(AlacenaSound sound) async {
    try {
      await initialize();
      if (!_enabled || !isSoundEnabled(sound)) return;
      final asset = _assets[sound];
      if (asset == null) return;

      final now = _clock();
      final previous = _lastPlayed[sound];
      if (previous != null &&
          now.difference(previous) < const Duration(milliseconds: 180)) {
        return;
      }
      _lastPlayed[sound] = now;
      if (_player.state == PlayerState.playing) {
        await _player.stop();
      }
      await _player.play(AssetSource(asset), volume: _volume);
    } catch (_) {
      // Missing audio assets or unavailable platform players must never
      // interrupt UI navigation or transactional saves.
    }
  }

  Future<void> dispose() async {
    try {
      await _player.dispose();
    } catch (_) {}
  }
}
