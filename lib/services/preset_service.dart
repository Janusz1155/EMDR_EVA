import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/preset.dart';
import '../models/app_state.dart';

class PresetService {
  static final PresetService _instance = PresetService._internal();
  factory PresetService() => _instance;
  PresetService._internal();

  static const String _presetKey = 'presets';
  static const int _maxPresets = 6;

  // Get all presets
  Future<List<Preset>> getPresets() async {
    final prefs = await SharedPreferences.getInstance();
    final presetsJson = prefs.getStringList(_presetKey) ?? [];
    
    final presets = <Preset>[];
    
    // Load saved presets
    for (int i = 0; i < presetsJson.length && i < _maxPresets; i++) {
      try {
        final json = jsonDecode(presetsJson[i]);
        presets.add(Preset.fromJson(json));
      } catch (e) {
        print('Error loading preset $i: $e');
        presets.add(Preset.empty(i));
      }
    }
    
    // Fill remaining slots with empty presets
    while (presets.length < _maxPresets) {
      presets.add(Preset.empty(presets.length));
    }
    
    return presets;
  }

  // Save a preset at specific index
  Future<bool> savePreset(int index, Preset preset) async {
    if (index < 0 || index >= _maxPresets) return false;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final presetsJson = prefs.getStringList(_presetKey) ?? List.filled(_maxPresets, '');
      
      // Ensure list has enough elements
      while (presetsJson.length < _maxPresets) {
        presetsJson.add('');
      }
      
      // Save the preset
      presetsJson[index] = jsonEncode(preset.toJson());
      
      await prefs.setStringList(_presetKey, presetsJson);
      print('Preset $index saved: ${preset.name}');
      return true;
    } catch (e) {
      print('Error saving preset $index: $e');
      return false;
    }
  }

  // Delete a preset (make it empty)
  Future<bool> deletePreset(int index) async {
    return await savePreset(index, Preset.empty(index));
  }

  // Create preset from current settings
  Preset createPresetFromSettings({
    required String name,
    required bool limiterActive,
    required bool setsMode,
    required int cyclesLimit,
    required int minutesLimit,
    required int secondsLimit,
    required int speedStep,
    required int intensity,
    required int activationTime,
    required String pulsationType,
    required String ledMode,
    bool? lampEnabled,
    int? lampBrightness,
    String? lampMode,
    String? lampColor,
    int? lampWidth,
    bool? pulsatorsEnabled,
    bool? headphonesEnabled,
    int? headphonesVolume,
    String? headphonesSoundType,
  }) {
    return Preset(
      name: name,
      limiterActive: limiterActive,
      setsMode: setsMode,
      cyclesLimit: cyclesLimit,
      minutesLimit: minutesLimit,
      secondsLimit: secondsLimit,
      speedStep: speedStep,
      intensity: intensity,
      activationTime: activationTime,
      pulsationType: pulsationType,
      ledMode: ledMode,
      lampEnabled: lampEnabled,
      lampBrightness: lampBrightness,
      lampMode: lampMode,
      lampColor: lampColor,
      lampWidth: lampWidth,
      pulsatorsEnabled: pulsatorsEnabled,
      headphonesEnabled: headphonesEnabled,
      headphonesVolume: headphonesVolume,
      headphonesSoundType: headphonesSoundType,
    );
  }

  // Load last used settings
  Future<Preset?> getLastUsedSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final lastSettingsJson = prefs.getString('last_settings');
    
    if (lastSettingsJson != null) {
      try {
        final json = jsonDecode(lastSettingsJson);
        return Preset.fromJson(json);
      } catch (e) {
        print('Error loading last settings: $e');
      }
    }
    
    return null;
  }

  // Save last used settings
  Future<bool> saveLastUsedSettings(Preset settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_settings', jsonEncode(settings.toJson()));
      return true;
    } catch (e) {
      print('Error saving last settings: $e');
      return false;
    }
  }

  // Clear all presets
  Future<bool> clearAllPresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_presetKey);
      print('All presets cleared');
      return true;
    } catch (e) {
      print('Error clearing presets: $e');
      return false;
    }
  }

  // Check if this is the first run
  Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isFirstRun') ?? true;
  }

  // Mark as not first run
  Future<void> markAsNotFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstRun', false);
  }

  // Set default presets
  Future<bool> setDefaultPresets() async {
    try {
      final defaultPresets = [
        // Preset 1 - Standardowy
        Preset(
          name: 'Preset 1',
          limiterActive: true,
          setsMode: true,
          cyclesLimit: 24,
          minutesLimit: 1,
          secondsLimit: 30,
          speedStep: 10,
          intensity: 30,
          activationTime: 100,
          pulsationType: 'S',
          ledMode: 'SYNC',
          lampEnabled: true,
          lampBrightness: 50,
          lampMode: 'SWEEP',
          lampColor: 'WHITE',
          lampWidth: 14,
          pulsatorsEnabled: true,
          headphonesEnabled: true,
          headphonesVolume: 50,
          headphonesSoundType: 'click1',
        ),
        // Preset 2 - Standardowy
        Preset(
          name: 'Preset 2',
          limiterActive: true,
          setsMode: true,
          cyclesLimit: 24,
          minutesLimit: 1,
          secondsLimit: 30,
          speedStep: 10,
          intensity: 30,
          activationTime: 100,
          pulsationType: 'S',
          ledMode: 'SYNC',
          lampEnabled: true,
          lampBrightness: 50,
          lampMode: 'SWEEP',
          lampColor: 'WHITE',
          lampWidth: 14,
          pulsatorsEnabled: true,
          headphonesEnabled: true,
          headphonesVolume: 50,
          headphonesSoundType: 'click1',
        ),
        // Preset 3 - Standardowy
        Preset(
          name: 'Preset 3',
          limiterActive: true,
          setsMode: true,
          cyclesLimit: 24,
          minutesLimit: 1,
          secondsLimit: 30,
          speedStep: 10,
          intensity: 30,
          activationTime: 100,
          pulsationType: 'S',
          ledMode: 'SYNC',
          lampEnabled: true,
          lampBrightness: 50,
          lampMode: 'SWEEP',
          lampColor: 'WHITE',
          lampWidth: 14,
          pulsatorsEnabled: true,
          headphonesEnabled: true,
          headphonesVolume: 50,
          headphonesSoundType: 'click1',
        ),
        // Preset 4 - Standardowy
        Preset(
          name: 'Preset 4',
          limiterActive: true,
          setsMode: true,
          cyclesLimit: 24,
          minutesLimit: 1,
          secondsLimit: 30,
          speedStep: 10,
          intensity: 30,
          activationTime: 100,
          pulsationType: 'S',
          ledMode: 'SYNC',
          lampEnabled: true,
          lampBrightness: 50,
          lampMode: 'SWEEP',
          lampColor: 'WHITE',
          lampWidth: 14,
          pulsatorsEnabled: true,
          headphonesEnabled: true,
          headphonesVolume: 50,
          headphonesSoundType: 'click1',
        ),
        // Preset 5 - Standardowy
        Preset(
          name: 'Preset 5',
          limiterActive: true,
          setsMode: true,
          cyclesLimit: 24,
          minutesLimit: 1,
          secondsLimit: 30,
          speedStep: 10,
          intensity: 30,
          activationTime: 100,
          pulsationType: 'S',
          ledMode: 'SYNC',
          lampEnabled: true,
          lampBrightness: 50,
          lampMode: 'SWEEP',
          lampColor: 'WHITE',
          lampWidth: 14,
          pulsatorsEnabled: true,
          headphonesEnabled: true,
          headphonesVolume: 50,
          headphonesSoundType: 'click1',
        ),
        // Preset 6 - Standardowy
        Preset(
          name: 'Preset 6',
          limiterActive: true,
          setsMode: true,
          cyclesLimit: 24,
          minutesLimit: 1,
          secondsLimit: 30,
          speedStep: 10,
          intensity: 30,
          activationTime: 100,
          pulsationType: 'S',
          ledMode: 'SYNC',
          lampEnabled: true,
          lampBrightness: 50,
          lampMode: 'SWEEP',
          lampColor: 'WHITE',
          lampWidth: 14,
          pulsatorsEnabled: true,
          headphonesEnabled: true,
          headphonesVolume: 50,
          headphonesSoundType: 'click1',
        ),
      ];

      // Save all default presets
      for (int i = 0; i < defaultPresets.length; i++) {
        await savePreset(i, defaultPresets[i]);
      }

      print('Default presets set successfully');
      return true;
    } catch (e) {
      print('Error setting default presets: $e');
      return false;
    }
  }

  // Reset to default presets
  Future<bool> resetToDefaults() async {
    try {
      await clearAllPresets();
      final success = await setDefaultPresets();
      if (success) {
        print('Reset to default presets successful');
      }
      return success;
    } catch (e) {
      print('Error resetting to defaults: $e');
      return false;
    }
  }

  Future<void> saveAppState(AppState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_app_state', state.toRawJson());
  }

  Future<AppState?> loadAppState() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('last_app_state');
    if (jsonString == null) return null;
    return AppState.fromRawJson(jsonString);
  }
} 