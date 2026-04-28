import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  
  ThemeMode _themeMode = ThemeMode.dark; // Domyślnie ciemny motyw
  
  ThemeMode get themeMode => _themeMode;
  
  // Jasny motyw (druga opcja)
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primarySwatch: Colors.blue,
    primaryColor: Colors.blue[600],
    scaffoldBackgroundColor: Colors.grey[500], // Szarość 500
    cardColor: Colors.white, // Naprawione: białe karty
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.blue[600],
      foregroundColor: Colors.white,
      elevation: 2,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black87),
      bodyMedium: TextStyle(color: Colors.black87),
      titleLarge: TextStyle(color: Colors.black87),
      titleMedium: TextStyle(color: Colors.black87),
    ),
    iconTheme: const IconThemeData(
      color: Colors.black87,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.blue[600];
        }
        return Colors.grey[400];
      }),
      trackColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.blue[200];
        }
        return Colors.grey[300];
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: Colors.blue[600],
      inactiveTrackColor: Colors.grey[300],
      thumbColor: Colors.blue[600],
      overlayColor: Colors.blue[200],
    ),
  );
  
  // Ciemny motyw (obecny - pierwsza opcja)
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primarySwatch: Colors.teal,
    primaryColor: Colors.teal,
    scaffoldBackgroundColor: Colors.grey[900],
    cardColor: Colors.grey[800],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey[800],
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      titleLarge: TextStyle(color: Colors.white),
      titleMedium: TextStyle(color: Colors.white),
    ),
    iconTheme: const IconThemeData(
      color: Colors.white,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.teal;
        }
        return Colors.grey[400];
      }),
      trackColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.teal.withOpacity(0.3);
        }
        return Colors.grey[700];
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: Colors.teal,
      inactiveTrackColor: Colors.grey[700],
      thumbColor: Colors.teal,
      overlayColor: Colors.teal.withOpacity(0.2),
    ),
  );
  
  // Inicjalizacja - wczytanie zapisanego motywu
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey) ?? 0; // 0 = dark, 1 = light, 2 = system
    _themeMode = ThemeMode.values[themeIndex];
    notifyListeners();
  }
  
  // Zmiana motywu
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    
    _themeMode = mode;
    notifyListeners();
    
    // Zapisz wybór
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index);
  }
  
  // Przełącz między jasnym a ciemnym
  Future<void> toggleTheme() async {
    final newMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newMode);
  }
  
  // Sprawdź czy aktualny motyw to jasny
  bool get isLightMode {
    if (_themeMode == ThemeMode.system) {
      // Dla systemowego motywu sprawdź preferencje systemu
      final window = WidgetsBinding.instance.window;
      return window.platformBrightness == Brightness.light;
    }
    return _themeMode == ThemeMode.light;
  }
  
  // Sprawdź czy aktualny motyw to ciemny
  bool get isDarkMode {
    if (_themeMode == ThemeMode.system) {
      final window = WidgetsBinding.instance.window;
      return window.platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }
} 