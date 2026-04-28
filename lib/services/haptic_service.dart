import 'package:vibration/vibration.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HapticService {
  static const String _hapticEnabledKey = 'haptic_enabled';
  static bool _isEnabled = true;

  /// Inicjalizacja serwisu haptyki
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool(_hapticEnabledKey) ?? true;
  }

  /// Sprawdzenie czy haptyka jest włączona
  static bool get isEnabled => _isEnabled;

  /// Włączenie/wyłączenie haptyki
  static Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticEnabledKey, enabled);
  }

  /// Lekka wibracja dla zwykłych przycisków (20ms)
  static Future<void> lightImpact() async {
    if (!_isEnabled) return;
    
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 20);
    }
  }

  /// Średnia wibracja dla ważnych akcji (20ms)
  static Future<void> mediumImpact() async {
    if (!_isEnabled) return;
    
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 20);
    }
  }

  /// Silna wibracja dla krytycznych akcji (20ms)
  static Future<void> heavyImpact() async {
    if (!_isEnabled) return;
    
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 20);
    }
  }

  /// Wibracja dla przycisków kolorów (20ms)
  static Future<void> colorButtonImpact() async {
    if (!_isEnabled) return;
    
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 20);
    }
  }

  /// Wibracja dla przełączników (20ms)
  static Future<void> switchImpact() async {
    if (!_isEnabled) return;
    
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 20);
    }
  }

  /// Wibracja dla sliderów - przy rozpoczęciu/zakończeniu przesuwania (20ms)
  static Future<void> sliderImpact() async {
    if (!_isEnabled) return;
    
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 20);
    }
  }

  /// Test haptyki - długa wibracja do sprawdzenia
  static Future<void> testHaptic() async {
    print('=== TEST HAPTIC ===');
    
    // Sprawdź czy wibrator jest dostępny
    final hasVibrator = await Vibration.hasVibrator();
    print('Has vibrator: $hasVibrator');
    
    // Sprawdź czy wibracje są włączone
    final hasAmplitudeControl = await Vibration.hasAmplitudeControl();
    print('Has amplitude control: $hasAmplitudeControl');
    
    // Sprawdź czy haptyka jest włączona w aplikacji
    print('Haptic enabled in app: $_isEnabled');
    
    if (hasVibrator == true) {
      print('Starting vibration test (500ms)...');
      Vibration.vibrate(duration: 500);
      print('Vibration test completed');
    } else {
      print('ERROR: No vibrator available on this device');
    }
  }

  /// Diagnostyka haptyki - sprawdź wszystkie ustawienia
  static Future<Map<String, dynamic>> diagnoseHaptic() async {
    final hasVibrator = await Vibration.hasVibrator();
    final hasAmplitudeControl = await Vibration.hasAmplitudeControl();
    
    return {
      'hasVibrator': hasVibrator,
      'hasAmplitudeControl': hasAmplitudeControl,
      'hapticEnabled': _isEnabled,
      'deviceInfo': 'Android device',
    };
  }
} 