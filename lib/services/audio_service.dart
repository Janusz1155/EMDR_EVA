import 'dart:async';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  // Osobne AudioPlayer dla każdego kanału
  final AudioPlayer _leftPlayer = AudioPlayer();
  final AudioPlayer _rightPlayer = AudioPlayer();
  
  bool _isInitialized = false;
  bool _headphonesEnabled = true;
  int _volume = 50;
  String _soundType = 'click1';

  // Osobne pliki dla lewego i prawego kanału
  final Map<String, Map<String, String>> _stereoSoundAssets = {
    'click1': {
      'left': 'assets/sounds/click1_left.mp3',
      'right': 'assets/sounds/click1_right.mp3',
    },
    'click2': {
      'left': 'assets/sounds/pop_left.mp3',
      'right': 'assets/sounds/pop_right.mp3',
    },
    'beep1': {
      'left': 'assets/sounds/beep1_left.wav',
      'right': 'assets/sounds/beep1-right_29.wav',
    },
    'beep2': {
      'left': 'assets/sounds/beep2_left.wav',
      'right': 'assets/sounds/beep2_right.wav',
    },
  };

  // Initialize the audio service
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await _leftPlayer.setVolume(_volume / 100.0);
      await _rightPlayer.setVolume(_volume / 100.0);

      await _loadSound(_soundType);
      _isInitialized = true;
      print('AudioService: Initialized successfully');
    } catch (e) {
      print('AudioService: Initialization error: $e');
    }
  }

  // Load a sound file (asset only)
  Future<void> _loadSound(String soundType) async {
    try {
      if (_stereoSoundAssets.containsKey(soundType)) {
        // Załaduj odpowiednie pliki dla każdego kanału
        await _leftPlayer.setAsset(_stereoSoundAssets[soundType]!['left']!);
        await _rightPlayer.setAsset(_stereoSoundAssets[soundType]!['right']!);
        print('AudioService: Loaded stereo assets for: $soundType');
      } else {
        print('AudioService: Unknown sound type: $soundType');
      }
    } catch (e) {
      print('AudioService: Error loading sound $soundType: $e');
    }
  }

  // Play sound (synchronized with pulsator activation)
  Future<void> playSound({String channel = 'left'}) async {
    if (!_isInitialized || !_headphonesEnabled) {
      print('AudioService: Cannot play sound - initialized: $_isInitialized, headphones: $_headphonesEnabled');
      return;
    }
    try {
      AudioPlayer player;
      String soundFile;
      
      switch (channel) {
        case 'left':
          player = _leftPlayer;
          soundFile = _stereoSoundAssets[_soundType]!['left']!;
          break;
        case 'right':
          player = _rightPlayer;
          soundFile = _stereoSoundAssets[_soundType]!['right']!;
          break;
        default:
          print('AudioService: Unknown channel: $channel');
          return;
      }
      
      // Odtwórz dźwięk bez przeładowywania pliku
      await player.seek(Duration.zero);
      await player.play();
      print('AudioService: Playing sound: $_soundType in $channel channel using file: $soundFile');
    } catch (e) {
      print('AudioService: Error playing sound: $e');
    }
  }

  // Play sound alternating between left and right channels
  Future<void> playSoundAlternating(int periodMs) async {
    if (!_isInitialized || !_headphonesEnabled) {
      return;
    }
    try {
      // Lewy kanał zawsze na początku cyklu
      await playSound(channel: 'left');
      
      // Prawy kanał w połowie cyklu (PER/2)
      int halfPeriod = periodMs ~/ 2;
      Timer(Duration(milliseconds: halfPeriod), () async {
        if (_isInitialized && _headphonesEnabled) {
          await playSound(channel: 'right');
        }
      });
    } catch (e) {
      print('AudioService: Error playing alternating sound: $e');
    }
  }

  // Play sound in left channel
  Future<void> playSoundLeft() async {
    await playSound(channel: 'left');
  }

  // Play sound in right channel  
  Future<void> playSoundRight() async {
    await playSound(channel: 'right');
  }

  // Update settings
  Future<void> updateSettings({
    bool? headphonesEnabled,
    int? volume,
    String? soundType,
  }) async {
    bool needsReload = false;
    if (headphonesEnabled != null) {
      _headphonesEnabled = headphonesEnabled;
      print('AudioService: Headphones enabled: $_headphonesEnabled');
    }
    if (volume != null && volume != _volume) {
      _volume = volume;
      await _leftPlayer.setVolume(_volume / 100.0);
      await _rightPlayer.setVolume(_volume / 100.0);
      print('AudioService: Volume set to: $_volume%');
    }
    if (soundType != null && soundType != _soundType) {
      _soundType = soundType;
      needsReload = true;
      print('AudioService: Sound type changed to: $_soundType');
    }

    if (needsReload) {
      await _loadSound(_soundType);
    }
  }

  // Test sound (for settings screen)
  Future<void> testSound() async {
    await playSound();
  }

  // Dispose resources
  Future<void> dispose() async {
    await _leftPlayer.dispose();
    await _rightPlayer.dispose();
    _isInitialized = false;
    print('AudioService: Disposed');
  }

  // Get current settings
  Map<String, dynamic> getSettings() {
    return {
      'headphonesEnabled': _headphonesEnabled,
      'volume': _volume,
      'soundType': _soundType,
    };
  }
} 