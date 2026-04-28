import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StateService {
  static final StateService _instance = StateService._internal();
  factory StateService() => _instance;
  StateService._internal();

  static const String _stateKey = 'app_state';
  static const String _lastSavedKey = 'last_saved_state';
  
  // Cache ostatniego zapisanego stanu do porównania
  Map<String, dynamic> _lastSavedState = {};
  bool _isInitialized = false;

  // Inicjalizacja serwisu
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSavedJson = prefs.getString(_lastSavedKey);
      if (lastSavedJson != null) {
        _lastSavedState = jsonDecode(lastSavedJson);
      }
      _isInitialized = true;
      print('StateService initialized');
    } catch (e) {
      print('Error initializing StateService: $e');
    }
  }

  // Zapisz tylko zmienione wartości
  Future<bool> saveChangedValues(Map<String, dynamic> currentState) async {
    if (!_isInitialized) await initialize();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final changedValues = <String, dynamic>{};
      
      // Sprawdź które wartości się zmieniły
      currentState.forEach((key, value) {
        if (!_lastSavedState.containsKey(key) || _lastSavedState[key] != value) {
          changedValues[key] = value;
        }
      });
      
      // Jeśli nie ma zmian, nie zapisuj
      if (changedValues.isEmpty) {
        return true;
      }
      
      // Wczytaj aktualny stan z pamięci
      final existingStateJson = prefs.getString(_stateKey);
      Map<String, dynamic> existingState = {};
      if (existingStateJson != null) {
        existingState = jsonDecode(existingStateJson);
      }
      
      // Dodaj tylko zmienione wartości
      existingState.addAll(changedValues);
      
      // Zapisz zaktualizowany stan
      await prefs.setString(_stateKey, jsonEncode(existingState));
      
      // Zaktualizuj cache ostatniego zapisanego stanu
      _lastSavedState.addAll(changedValues);
      await prefs.setString(_lastSavedKey, jsonEncode(_lastSavedState));
      
      print('StateService: Saved ${changedValues.length} changed values: ${changedValues.keys.join(', ')}');
      return true;
    } catch (e) {
      print('Error saving state: $e');
      return false;
    }
  }

  // Zapisz wszystkie wartości (pełny backup)
  Future<bool> saveAllValues(Map<String, dynamic> state) async {
    if (!_isInitialized) await initialize();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_stateKey, jsonEncode(state));
      _lastSavedState = Map.from(state);
      await prefs.setString(_lastSavedKey, jsonEncode(_lastSavedState));
      
      print('StateService: Saved all ${state.length} values');
      return true;
    } catch (e) {
      print('Error saving all state: $e');
      return false;
    }
  }

  // Wczytaj wszystkie zapisane wartości
  Future<Map<String, dynamic>> loadAllValues() async {
    if (!_isInitialized) await initialize();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final stateJson = prefs.getString(_stateKey);
      
      if (stateJson != null) {
        final state = jsonDecode(stateJson);
        print('StateService: Loaded ${state.length} values');
        return state;
      }
      
      print('StateService: No saved state found, returning empty map');
      return {};
    } catch (e) {
      print('Error loading state: $e');
      return {};
    }
  }

  // Wczytaj konkretną wartość
  Future<T?> loadValue<T>(String key, T defaultValue) async {
    if (!_isInitialized) await initialize();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final stateJson = prefs.getString(_stateKey);
      
      if (stateJson != null) {
        final state = jsonDecode(stateJson);
        final value = state[key];
        
        if (value != null) {
          return value as T;
        }
      }
      
      return defaultValue;
    } catch (e) {
      print('Error loading value $key: $e');
      return defaultValue;
    }
  }

  // Wyczyść wszystkie zapisane wartości
  Future<bool> clearAllValues() async {
    if (!_isInitialized) await initialize();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_stateKey);
      await prefs.remove(_lastSavedKey);
      _lastSavedState.clear();
      
      print('StateService: Cleared all values');
      return true;
    } catch (e) {
      print('Error clearing state: $e');
      return false;
    }
  }

  // Sprawdź czy wartość istnieje
  Future<bool> hasValue(String key) async {
    if (!_isInitialized) await initialize();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final stateJson = prefs.getString(_stateKey);
      
      if (stateJson != null) {
        final state = jsonDecode(stateJson);
        return state.containsKey(key);
      }
      
      return false;
    } catch (e) {
      print('Error checking value $key: $e');
      return false;
    }
  }

  // Pobierz listę wszystkich kluczy
  Future<List<String>> getAllKeys() async {
    if (!_isInitialized) await initialize();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final stateJson = prefs.getString(_stateKey);
      
      if (stateJson != null) {
        final state = jsonDecode(stateJson);
        return state.keys.toList();
      }
      
      return [];
    } catch (e) {
      print('Error getting keys: $e');
      return [];
    }
  }

  // Power mode management - Key renamed and logic reversed based on user feedback
  static const String _powerModeKey = 'power_mode_allow_charging';

  // Wczytaj tryb PWR
  Future<bool> getPowerMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_powerModeKey) ?? false; // Domyślnie false = PWR=0 (blokuje pracę)
  }

  // Zapisz tryb PWR
  Future<bool> setPowerMode(bool allowCharging) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_powerModeKey, allowCharging);
    print('StateService: Power mode set to: ${allowCharging ? "PWR=1 (allow)" : "PWR=0 (block)"}');
    return true;
  }
} 