import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class AmbientSound {
  final String id;
  final String name;
  final String description;
  final String file;
  final IconData icon;
  const AmbientSound(
      this.id, this.name, this.description, this.file, this.icon);
}

const kSounds = <AmbientSound>[
  AmbientSound('rain', 'Pluie', 'Pluie douce avec gouttes', 'sounds/pluie.wav',
      Icons.water_drop),
  AmbientSound('forest', 'Foret', 'Vent dans les arbres et oiseaux',
      'sounds/foret.wav', Icons.park),
  AmbientSound('fire', 'Cheminee', 'Feu qui crepite', 'sounds/cheminee.wav',
      Icons.local_fire_department),
  AmbientSound('white', 'Bruit blanc', 'Masque les bruits autour',
      'sounds/bruit_blanc.wav', Icons.graphic_eq),
  AmbientSound('pink', 'Bruit rose', 'Plus doux et equilibre',
      'sounds/bruit_rose.wav', Icons.waves),
  AmbientSound('brown', 'Bruit brun', 'Grave et profond',
      'sounds/bruit_brun.wav', Icons.equalizer),
  AmbientSound('lofi', 'Lo-fi', 'Accords doux en boucle', 'sounds/lofi.wav',
      Icons.music_note),
];

class AmbientProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  String? currentId;
  bool playing = false;
  double volume = 0.6;
  int? sleepMinutes;
  DateTime? sleepAt;
  String? error;
  Timer? _sleepTimer;

  AmbientProvider() {
    _player.setReleaseMode(ReleaseMode.loop);
  }

  Future<void> toggle(AmbientSound s) async {
    if (currentId == s.id && playing) {
      await stop();
      return;
    }
    try {
      error = null;
      await _player.setVolume(volume);
      await _player.play(AssetSource(s.file));
      currentId = s.id;
      playing = true;
    } catch (_) {
      error = 'Lecture impossible sur cet appareil.';
      playing = false;
    }
    notifyListeners();
  }

  Future<void> stop() async {
    await _player.stop();
    stopSilently();
    notifyListeners();
  }

  // utilise a la deconnexion (sans notifier pendant un build)
  void stopSilently() {
    if (playing) _player.stop();
    playing = false;
    currentId = null;
    _sleepTimer?.cancel();
    _sleepTimer = null;
    sleepMinutes = null;
    sleepAt = null;
  }

  Future<void> setVolume(double v) async {
    volume = v;
    notifyListeners();
    await _player.setVolume(v);
  }

  void setSleep(int? minutes) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    sleepMinutes = minutes;
    sleepAt = null;
    if (minutes != null) {
      sleepAt = DateTime.now().add(Duration(minutes: minutes));
      _sleepTimer = Timer(Duration(minutes: minutes), () => stop());
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _player.dispose();
    super.dispose();
  }
}
