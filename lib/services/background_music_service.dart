import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BackgroundMusicService extends ChangeNotifier {
  static final BackgroundMusicService _instance = BackgroundMusicService._internal();
  factory BackgroundMusicService() => _instance;
  BackgroundMusicService._internal() {
    // Initialize app lifecycle event handling
    SystemChannels.lifecycle.setMessageHandler((msg) {
      debugPrint('App state changed to: $msg');
      if (msg != null) {
        _handleAppLifecycleState(msg);
      }
      return Future.value(msg);
    });
  }

  void _handleAppLifecycleState(String state) {
    if (state == 'AppLifecycleState.paused' || 
        state == 'AppLifecycleState.inactive') {
      // Pause music when app goes to background or becomes inactive
      if (_isPlaying) {
        pauseBackgroundMusic();
      }
    } else if (state == 'AppLifecycleState.resumed') {
      // Resume music when app comes back to foreground
      if (_isEnabled && !_isPlaying) {
        resumeBackgroundMusic();
      }
    }
  }

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isEnabled = true;
  double _volume = 0.3; // Child-friendly volume level

  bool get isPlaying => _isPlaying;
  bool get isEnabled => _isEnabled;
  double get volume => _volume;

  Future<void> playBackgroundMusic() async {
    if (!_isEnabled) return;
    
    try {
      // Stop any currently playing music first
      await _audioPlayer.stop();
      
      // Set up looping and volume
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setVolume(_volume);
      
      // Play the background_music.mp3 file
      await _audioPlayer.play(AssetSource('audio/music/background_music.mp3'));
      
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      print('Error playing background music: $e');
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> stopBackgroundMusic() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      notifyListeners();
    } catch (e) {
      print('Error stopping background music: $e');
    }
  }

  Future<void> pauseBackgroundMusic() async {
    try {
      await _audioPlayer.pause();
      _isPlaying = false;
      notifyListeners();
    } catch (e) {
      print('Error pausing background music: $e');
    }
  }

  Future<void> resumeBackgroundMusic() async {
    if (!_isEnabled) return;
    
    try {
      await _audioPlayer.resume();
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      print('Error resuming background music: $e');
    }
  }

  void toggleMusic() {
    _isEnabled = !_isEnabled;
    if (_isEnabled) {
      playBackgroundMusic();
    } else {
      stopBackgroundMusic();
    }
    notifyListeners();
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
    _audioPlayer.setVolume(_volume);
    notifyListeners();
  }

  // Initialize the service and start playing music
  Future<void> initialize() async {
    await playBackgroundMusic();
  }


  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
