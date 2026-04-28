import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/translations.dart';
import '../services/haptic_service.dart';
import '../services/theme_provider.dart';
import 'package:provider/provider.dart';

class LimiterSettingsScreen extends StatefulWidget {
  final int initialCycles;
  final int initialMinutes;
  final int initialSeconds;
  final bool initialActive;
  final bool initialSetsMode;
  const LimiterSettingsScreen({
    super.key,
    required this.initialCycles,
    this.initialMinutes = 1,
    this.initialSeconds = 30,
    this.initialActive = true,
    this.initialSetsMode = true,
  });

  @override
  State<LimiterSettingsScreen> createState() => _LimiterSettingsScreenState();
}

class _LimiterSettingsScreenState extends State<LimiterSettingsScreen> {
  // 0 = wyłączony, 1 = tryb czasu, 2 = tryb cykli
  int limiterMode = 2; // domyślnie tryb cykli
  int cycles = 0;
  int minutes = 0;
  int seconds = 0;
  
  // Zaprogramowane wartości presetów cykli (domyślne wartości)
  int preset1 = 6;
  int preset2 = 24;
  int preset3 = 36;
  int preset4 = 42;
  
  // Klucze dla SharedPreferences - presety cykli
  static const String _preset1Key = 'limiter_cycle_preset_1';
  static const String _preset2Key = 'limiter_cycle_preset_2';
  static const String _preset3Key = 'limiter_cycle_preset_3';
  static const String _preset4Key = 'limiter_cycle_preset_4';
  
  // Klucze dla SharedPreferences - presety czasu
  static const String _timePreset1Key = 'limiter_time_preset_1';
  static const String _timePreset2Key = 'limiter_time_preset_2';
  static const String _timePreset3Key = 'limiter_time_preset_3';
  static const String _timePreset4Key = 'limiter_time_preset_4';
  
  // Zaprogramowane wartości presetów czasu (w minutach) - domyślne wartości
  int timePreset1 = 5;
  int timePreset2 = 10;
  int timePreset3 = 15;
  int timePreset4 = 45;
  
  // Stan dla animacji naciśnięcia klawiszy presetów cykli
  bool isPreset1Pressed = false;
  bool isPreset2Pressed = false;
  bool isPreset3Pressed = false;
  bool isPreset4Pressed = false;
  
  // Stan dla animacji naciśnięcia klawiszy presetów czasu
  bool isTimePreset1Pressed = false;
  bool isTimePreset2Pressed = false;
  bool isTimePreset3Pressed = false;
  bool isTimePreset4Pressed = false;
  
  // Aktywne presety (zachowują ramkę i cień)
  int activeCyclePreset = 0; // 0 = brak aktywnego, 1-4 = numer aktywnego presetu
  int activeTimePreset = 0; // 0 = brak aktywnego, 1-4 = numer aktywnego presetu
  
  bool _isOkPressed = false;

  @override
  void initState() {
    super.initState();
    // Konwertuj stare wartości na nowy format
    if (!widget.initialActive) {
      limiterMode = 0; // wyłączony
    } else if (widget.initialSetsMode) {
      limiterMode = 2; // tryb cykli
    } else {
      limiterMode = 1; // tryb czasu
    }
    cycles = widget.initialCycles;
    minutes = widget.initialMinutes;
    seconds = widget.initialSeconds;
    
    // Reset stanu animacji klawiszy presetów
    isPreset1Pressed = false;
    isPreset2Pressed = false;
    isPreset3Pressed = false;
    isPreset4Pressed = false;
    isTimePreset1Pressed = false;
    isTimePreset2Pressed = false;
    isTimePreset3Pressed = false;
    isTimePreset4Pressed = false;
    
    // Inicjalizacja aktywnych presetów
    activeCyclePreset = 0;
    activeTimePreset = 0;
    
    // Załaduj zapisane wartości presetów cykli i czasu
    _loadCyclePresets();
    _loadTimePresets();
  }
  
  // Załaduj zapisane wartości presetów cykli z SharedPreferences
  Future<void> _loadCyclePresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        preset1 = prefs.getInt(_preset1Key) ?? 6;
        preset2 = prefs.getInt(_preset2Key) ?? 24;
        preset3 = prefs.getInt(_preset3Key) ?? 36;
        preset4 = prefs.getInt(_preset4Key) ?? 42;
      });
      print('LimiterSettings: Loaded cycle presets - preset1: $preset1, preset2: $preset2, preset3: $preset3, preset4: $preset4');
    } catch (e) {
      print('LimiterSettings: Error loading cycle presets: $e');
    }
  }
  
  // Zapisz wartość presetu cykli do SharedPreferences
  Future<void> _saveCyclePreset(int presetNumber, int value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String key;
      switch (presetNumber) {
        case 1: key = _preset1Key; break;
        case 2: key = _preset2Key; break;
        case 3: key = _preset3Key; break;
        case 4: key = _preset4Key; break;
        default: return;
      }
      await prefs.setInt(key, value);
      print('LimiterSettings: Saved cycle preset $presetNumber = $value');
    } catch (e) {
      print('LimiterSettings: Error saving cycle preset $presetNumber: $e');
    }
  }
  
  // Załaduj zapisane wartości presetów czasu z SharedPreferences
  Future<void> _loadTimePresets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        timePreset1 = prefs.getInt(_timePreset1Key) ?? 5;
        timePreset2 = prefs.getInt(_timePreset2Key) ?? 10;
        timePreset3 = prefs.getInt(_timePreset3Key) ?? 15;
        timePreset4 = prefs.getInt(_timePreset4Key) ?? 45;
      });
      print('LimiterSettings: Loaded time presets - timePreset1: $timePreset1, timePreset2: $timePreset2, timePreset3: $timePreset3, timePreset4: $timePreset4');
    } catch (e) {
      print('LimiterSettings: Error loading time presets: $e');
    }
  }
  
  // Zapisz wartość presetu czasu do SharedPreferences
  Future<void> _saveTimePreset(int presetNumber, int value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String key;
      switch (presetNumber) {
        case 1: key = _timePreset1Key; break;
        case 2: key = _timePreset2Key; break;
        case 3: key = _timePreset3Key; break;
        case 4: key = _timePreset4Key; break;
        default: return;
      }
      await prefs.setInt(key, value);
      print('LimiterSettings: Saved time preset $presetNumber = $value');
    } catch (e) {
      print('LimiterSettings: Error saving time preset $presetNumber: $e');
    }
  }

  void _changeMinutes(int delta) {
    setState(() {
      minutes = (minutes + delta).clamp(0, 99);
    });
  }

  void _changeSeconds(int delta) {
    setState(() {
      seconds = (seconds + delta).clamp(0, 59);
    });
  }

  double _dragStartMin = 0;
  double _dragStartSec = 0;

  Future<void> _handleBackButton() async {
    print('LimiterSettingsScreen: _handleBackButton - saving changes');
    print('  limiterMode: $limiterMode');
    print('  cycles: $cycles');
    print('  minutes: $minutes');
    print('  seconds: $seconds');
    
    // Konwertuj nowy format na stary dla kompatybilności
    bool active = limiterMode > 0;
    bool setsMode = limiterMode == 2;
    
    // Zwróć dane tak jak przycisk OK
    Navigator.pop(context, setsMode
      ? {'mode': 'sets', 'cycles': cycles, 'active': active}
      : {'mode': 'time', 'minutes': minutes, 'seconds': seconds, 'active': active}
    );
  }

  Widget _buildCyclePresetButton(int presetNumber) {
    int value;
    bool isPressed;
    bool isActive;
    switch (presetNumber) {
      case 1: 
        value = preset1; 
        isPressed = isPreset1Pressed;
        isActive = activeCyclePreset == 1;
        break;
      case 2: 
        value = preset2; 
        isPressed = isPreset2Pressed;
        isActive = activeCyclePreset == 2;
        break;
      case 3: 
        value = preset3; 
        isPressed = isPreset3Pressed;
        isActive = activeCyclePreset == 3;
        break;
      case 4: 
        value = preset4; 
        isPressed = isPreset4Pressed;
        isActive = activeCyclePreset == 4;
        break;
      default: 
        value = 0; 
        isPressed = false;
        isActive = false;
    }

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return GestureDetector(
      onTapDown: (_) async {
        await HapticService.lightImpact();
        setState(() {
          switch (presetNumber) {
            case 1: isPreset1Pressed = true; break;
            case 2: isPreset2Pressed = true; break;
            case 3: isPreset3Pressed = true; break;
            case 4: isPreset4Pressed = true; break;
          }
        });
      },
      onTapUp: (_) {
        setState(() {
          switch (presetNumber) {
            case 1: isPreset1Pressed = false; break;
            case 2: isPreset2Pressed = false; break;
            case 3: isPreset3Pressed = false; break;
            case 4: isPreset4Pressed = false; break;
          }
        });
        setState(() {
          cycles = value;
          // Jeśli preset nie jest aktywny, aktywuj go i dezaktywuj preset czasu
          if (activeCyclePreset != presetNumber) {
            activeCyclePreset = presetNumber;
            activeTimePreset = 0;
          }
          // Jeśli preset jest już aktywny, nie zmieniaj stanu - tylko ładuj ponownie
        });
      },
      onTapCancel: () {
        setState(() {
          switch (presetNumber) {
            case 1: isPreset1Pressed = false; break;
            case 2: isPreset2Pressed = false; break;
            case 3: isPreset3Pressed = false; break;
            case 4: isPreset4Pressed = false; break;
          }
        });
      },
      onLongPress: () async {
        await HapticService.mediumImpact();
        // Ustaw stan naciśnięcia dla długiego naciśnięcia (taki sam jak przy krótkim)
        setState(() {
          switch (presetNumber) {
            case 1: isPreset1Pressed = true; break;
            case 2: isPreset2Pressed = true; break;
            case 3: isPreset3Pressed = true; break;
            case 4: isPreset4Pressed = true; break;
          }
        });
        // Długie przytrzymanie zapisuje aktualną wartość do presetu
        int newValue = cycles;
        setState(() {
          switch (presetNumber) {
            case 1: preset1 = newValue; break;
            case 2: preset2 = newValue; break;
            case 3: preset3 = newValue; break;
            case 4: preset4 = newValue; break;
          }
        });
        // Zapisz wartość do SharedPreferences
        await _saveCyclePreset(presetNumber, newValue);
        // Reset stanu naciśnięcia po zapisaniu
        setState(() {
          switch (presetNumber) {
            case 1: isPreset1Pressed = false; break;
            case 2: isPreset2Pressed = false; break;
            case 3: isPreset3Pressed = false; break;
            case 4: isPreset4Pressed = false; break;
          }
        });
        // Pokaż komunikat o zapisaniu
        final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
        final isLightMode = themeProvider.isLightMode;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Translations.tr('value_saved', {
                'value': cycles.toString(),
                'preset': presetNumber.toString(),
              }),
              style: TextStyle(
                color: isLightMode ? Colors.black87 : Colors.white,
              ),
            ),
            backgroundColor: Colors.grey[400],
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(
              bottom: MediaQuery.of(context).size.height * 0.6,
              left: 24,
              right: 24,
            ),
          ),
        );
      },
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: themeProvider.isLightMode 
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isActive
                  ? [
                      Colors.grey[400]!,
                      Colors.grey[500]!,
                      Colors.grey[600]!,
                    ]
                  : [
                      Colors.grey[200]!,
                      Colors.grey[300]!,
                      Colors.grey[400]!,
                    ],
              )
            : null,
          color: themeProvider.isLightMode ? null : Colors.grey[700]!,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: themeProvider.isLightMode 
              ? (isPressed || isActive) ? Colors.white : Colors.transparent
              : isActive ? Colors.white : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
            if (themeProvider.isLightMode && (isPressed || isActive)) ...[
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
            if (!themeProvider.isLightMode && isActive) ...[
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ],
        ),
        child: Text(
          value.toString(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: themeProvider.isLightMode ? Colors.grey[800]! : Colors.white,
          ),
        ),
      ),
        );
      },
    );
  }

  Widget _buildTimePresetButton(int presetNumber) {
    int value;
    bool isPressed;
    bool isActive;
    switch (presetNumber) {
      case 1: 
        value = timePreset1; 
        isPressed = isTimePreset1Pressed;
        isActive = activeTimePreset == 1;
        break;
      case 2: 
        value = timePreset2; 
        isPressed = isTimePreset2Pressed;
        isActive = activeTimePreset == 2;
        break;
      case 3: 
        value = timePreset3; 
        isPressed = isTimePreset3Pressed;
        isActive = activeTimePreset == 3;
        break;
      case 4: 
        value = timePreset4; 
        isPressed = isTimePreset4Pressed;
        isActive = activeTimePreset == 4;
        break;
      default: 
        value = 0; 
        isPressed = false;
        isActive = false;
    }
    
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return GestureDetector(
      onTapDown: (_) async {
        await HapticService.lightImpact();
        setState(() {
          switch (presetNumber) {
            case 1: isTimePreset1Pressed = true; break;
            case 2: isTimePreset2Pressed = true; break;
            case 3: isTimePreset3Pressed = true; break;
            case 4: isTimePreset4Pressed = true; break;
          }
        });
      },
      onTapUp: (_) {
        setState(() {
          switch (presetNumber) {
            case 1: isTimePreset1Pressed = false; break;
            case 2: isTimePreset2Pressed = false; break;
            case 3: isTimePreset3Pressed = false; break;
            case 4: isTimePreset4Pressed = false; break;
          }
        });
        setState(() {
          minutes = value;
          seconds = 0; // Reset sekund do 0
          // Jeśli preset nie jest aktywny, aktywuj go i dezaktywuj preset cykli
          if (activeTimePreset != presetNumber) {
            activeTimePreset = presetNumber;
            activeCyclePreset = 0;
          }
          // Jeśli preset jest już aktywny, nie zmieniaj stanu - tylko ładuj ponownie
        });
      },
      onTapCancel: () {
        setState(() {
          switch (presetNumber) {
            case 1: isTimePreset1Pressed = false; break;
            case 2: isTimePreset2Pressed = false; break;
            case 3: isTimePreset3Pressed = false; break;
            case 4: isTimePreset4Pressed = false; break;
          }
        });
      },
      onLongPress: () async {
        await HapticService.mediumImpact();
        // Ustaw stan naciśnięcia dla długiego naciśnięcia (taki sam jak przy krótkim)
        setState(() {
          switch (presetNumber) {
            case 1: isTimePreset1Pressed = true; break;
            case 2: isTimePreset2Pressed = true; break;
            case 3: isTimePreset3Pressed = true; break;
            case 4: isTimePreset4Pressed = true; break;
          }
        });
        // Długie przytrzymanie zapisuje aktualny czas do presetu
        int newValue = minutes;
        setState(() {
          switch (presetNumber) {
            case 1: timePreset1 = newValue; break;
            case 2: timePreset2 = newValue; break;
            case 3: timePreset3 = newValue; break;
            case 4: timePreset4 = newValue; break;
          }
        });
        // Zapisz wartość do SharedPreferences
        await _saveTimePreset(presetNumber, newValue);
        // Reset stanu naciśnięcia po zapisaniu
        setState(() {
          switch (presetNumber) {
            case 1: isTimePreset1Pressed = false; break;
            case 2: isTimePreset2Pressed = false; break;
            case 3: isTimePreset3Pressed = false; break;
            case 4: isTimePreset4Pressed = false; break;
          }
        });
        // Pokaż komunikat o zapisaniu
        final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
        final isLightMode = themeProvider.isLightMode;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Translations.tr('value_saved', {
                'value': '${minutes}m',
                'preset': presetNumber.toString(),
              }),
              style: TextStyle(
                color: isLightMode ? Colors.black87 : Colors.white,
              ),
            ),
            backgroundColor: Colors.grey[400],
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(
              bottom: MediaQuery.of(context).size.height * 0.6,
              left: 24,
              right: 24,
            ),
          ),
        );
      },
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: themeProvider.isLightMode 
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isActive
                  ? [
                      Colors.grey[400]!,
                      Colors.grey[500]!,
                      Colors.grey[600]!,
                    ]
                  : [
                      Colors.grey[200]!,
                      Colors.grey[300]!,
                      Colors.grey[400]!,
                    ],
              )
            : null,
          color: themeProvider.isLightMode ? null : Colors.grey[700]!,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: themeProvider.isLightMode 
              ? (isPressed || isActive) ? Colors.white : Colors.transparent
              : isActive ? Colors.white : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
            if (themeProvider.isLightMode && (isPressed || isActive)) ...[
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
            if (!themeProvider.isLightMode && isActive) ...[
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ],
        ),
        child: Text(
          '${value}m',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: themeProvider.isLightMode ? Colors.grey[800]! : Colors.white,
          ),
        ),
      ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return WillPopScope(
          onWillPop: () async {
            await _handleBackButton();
            return false; // Zapobiegamy domyślnemu zachowaniu, bo już wywołaliśmy Navigator.pop
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text('KONTROLA SESJI'),
              backgroundColor: themeProvider.isLightMode ? Colors.blue[600] : Colors.grey[850],
              foregroundColor: Colors.white,
            ),
          backgroundColor: themeProvider.isLightMode ? Colors.grey[100] : Colors.grey[900],
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // LIMITER MODE SECTION
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: themeProvider.isLightMode ? Colors.white : Colors.grey[850],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                                                         child: Text(
                               limiterMode == 0 
                                 ? 'Limitowanie sesji wyłączone'
                                 : limiterMode == 1 
                                   ? 'Odliczanie ustawionego czasu'
                                   : 'Odliczanie ustawionych cykli',
                               style: TextStyle(
                                 color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                                 fontSize: 14,
                               ),
                             ),
                          ),
                          Row(
                            children: [
                              // Limiter control button (wyłączony)
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                                      return GestureDetector(
                      onTapDown: (_) async {
                        await HapticService.lightImpact();
                        setState(() => limiterMode = 0);
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: themeProvider.isLightMode 
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.grey[200]!,
                                  Colors.grey[300]!,
                                  Colors.grey[400]!,
                                ],
                              )
                            : null,
                          color: themeProvider.isLightMode ? null : Colors.grey[700],
                          borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: limiterMode == 0 ? Colors.white : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                          if (limiterMode == 0) ...[
                                            BoxShadow(
                                              color: Colors.white.withOpacity(0.5),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.block,
                                        color: limiterMode == 0 ? Colors.white : Colors.grey[500],
                                        size: 24,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 12),
                              // Time mode button
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTapDown: (_) async {
                                      await HapticService.lightImpact();
                                      setState(() => limiterMode = 1);
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        gradient: themeProvider.isLightMode 
                                          ? LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Colors.grey[200]!,
                                                Colors.grey[300]!,
                                                Colors.grey[400]!,
                                              ],
                                            )
                                          : null,
                                        color: themeProvider.isLightMode ? null : Colors.grey[700],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: limiterMode == 1 ? Colors.white : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                          if (limiterMode == 1) ...[
                                            BoxShadow(
                                              color: Colors.white.withOpacity(0.5),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.access_alarms,
                                        color: limiterMode == 1 ? Colors.white : Colors.grey[500],
                                        size: 24,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 12),
                              // Cycles mode button
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTapDown: (_) async {
                                      await HapticService.lightImpact();
                                      setState(() => limiterMode = 2);
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        gradient: themeProvider.isLightMode 
                                          ? LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Colors.grey[200]!,
                                                Colors.grey[300]!,
                                                Colors.grey[400]!,
                                              ],
                                            )
                                          : null,
                                        color: themeProvider.isLightMode ? null : Colors.grey[700],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: limiterMode == 2 ? Colors.white : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                          if (limiterMode == 2) ...[
                                            BoxShadow(
                                              color: Colors.white.withOpacity(0.5),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.repeat,
                                        color: limiterMode == 2 ? Colors.white : Colors.grey[500],
                                        size: 24,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 2),
                  
                  // CYCLES SECTION
                  if (limiterMode == 2)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: themeProvider.isLightMode ? Colors.white : Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Liczba cykli',
                              style: TextStyle(
                                color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Center(
                              child: NumberPicker(
                                minValue: 0,
                                maxValue: 999,
                                value: cycles,
                                onChanged: (v) => setState(() => cycles = v),
                                axis: Axis.vertical,
                                itemWidth: 120,
                                itemHeight: 56,
                                textStyle: TextStyle(
                                  color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white54, 
                                  fontSize: 28
                                ),
                                selectedTextStyle: TextStyle(
                                  color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white,
                                  fontSize: 44,
                                  fontWeight: FontWeight.bold,
                                ),
                                textMapper: (String value) => int.parse(value).toString().padLeft(3, '0'),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: themeProvider.isLightMode ? Colors.grey[400]! : Colors.white24, 
                                      width: 2
                                    ),
                                    bottom: BorderSide(
                                      color: themeProvider.isLightMode ? Colors.grey[400]! : Colors.white24, 
                                      width: 2
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Presety cykli
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildCyclePresetButton(1),
                                _buildCyclePresetButton(2),
                                _buildCyclePresetButton(3),
                                _buildCyclePresetButton(4),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 2),
                  
                  // TIME SECTION
                  if (limiterMode == 1)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: themeProvider.isLightMode ? Colors.white : Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Czas trwania',
                              style: TextStyle(
                                color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Minuty
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      NumberPicker(
                                        minValue: 0,
                                        maxValue: 99,
                                        value: minutes,
                                        onChanged: (v) => setState(() => minutes = v),
                                        axis: Axis.vertical,
                                        itemWidth: 80,
                                        itemHeight: 56,
                                        textStyle: TextStyle(
                                          color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white54, 
                                          fontSize: 28
                                        ),
                                        selectedTextStyle: TextStyle(
                                          color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white,
                                          fontSize: 44,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            top: BorderSide(
                                              color: themeProvider.isLightMode ? Colors.grey[400]! : Colors.white24, 
                                              width: 2
                                            ),
                                            bottom: BorderSide(
                                              color: themeProvider.isLightMode ? Colors.grey[400]! : Colors.white24, 
                                              width: 2
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        Translations.tr('minutes'),
                                        style: TextStyle(
                                          color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white70,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 16),
                                  // Sekundy
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      NumberPicker(
                                        minValue: 0,
                                        maxValue: 59,
                                        value: seconds,
                                        onChanged: (v) => setState(() => seconds = v),
                                        axis: Axis.vertical,
                                        itemWidth: 80,
                                        itemHeight: 56,
                                        textStyle: TextStyle(
                                          color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white54, 
                                          fontSize: 28
                                        ),
                                        selectedTextStyle: TextStyle(
                                          color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white,
                                          fontSize: 44,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            top: BorderSide(
                                              color: themeProvider.isLightMode ? Colors.grey[400]! : Colors.white24, 
                                              width: 2
                                            ),
                                            bottom: BorderSide(
                                              color: themeProvider.isLightMode ? Colors.grey[400]! : Colors.white24, 
                                              width: 2
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        Translations.tr('seconds'),
                                        style: TextStyle(
                                          color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white70,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Presety czasu
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildTimePresetButton(1),
                                _buildTimePresetButton(2),
                                _buildTimePresetButton(3),
                                _buildTimePresetButton(4),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  const SizedBox(height: 2),
                  
                  // PUSTY KONTENER GDY WYŁĄCZONE LIMITOWANIE
                  if (limiterMode == 0)
                    Container(
                      width: double.infinity,
                      height: 180, // Zwiększona wysokość dla napisu + licznika
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: themeProvider.isLightMode ? Colors.white : Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bez limitu czasu',
                            style: TextStyle(
                              color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Expanded(
                            child: Center(
                              child: Text(
                                '00:00',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 72,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  const Spacer(),
                  
                  // OK BUTTON
                  Consumer<ThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return GestureDetector(
                        onTapDown: (_) async {
                          await HapticService.lightImpact();
                          setState(() => _isOkPressed = true);
                        },
                        onTapUp: (_) => setState(() => _isOkPressed = false),
                        onTapCancel: () => setState(() => _isOkPressed = false),
                        onTap: () async {
                          await _handleBackButton();
                        },
                        child: Container(
                          width: double.infinity,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: themeProvider.isLightMode 
                              ? const Color(0xFF314478) 
                              : Colors.teal[700]!,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _isOkPressed ? Colors.white : Colors.transparent,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                              if (_isOkPressed) ...[
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ],
                            ],
                          ),
                          child: const Text(
                            'OK',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        );
      },
    );
  }
} 