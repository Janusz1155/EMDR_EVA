import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';
import 'limiter_settings_screen.dart';
import 'pulsator_settings_screen.dart';
import 'lamp_settings_screen.dart';
import 'settings_screen.dart';
import '../widgets/start_stop_controller.dart';
import '../widgets/preset_buttons.dart';
import '../models/preset.dart';
import '../services/bluetooth_service.dart';
import '../services/audio_service.dart';
import '../services/battery_service.dart';
import '../services/haptic_service.dart';
import '../widgets/ble_overlay.dart';
import 'headphones_settings_screen.dart';
import '../utils/translations.dart';
import 'package:flutter/services.dart';
import '../models/app_state.dart';
import '../services/preset_service.dart';
import '../services/theme_provider.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  
  // Limiter settings
  int limiterMode = 0; // 0 = wyłączony, 1 = czas, 2 = cykle
  int cyclesLimit = 10;
  int minutesLimit = 5;
  int secondsLimit = 0;
  int currentCycle = 0;
  int elapsedSeconds = 0;
  bool blink = false;

  
  // Pulsator settings
  int intensity = 100;
  int activationTime = 100;
  String pulsationType = 'S';
  String ledMode = 'SYNC';
  bool pulsatorsEnabled = true; // Dodajemy pole do przechowywania stanu pulsatorów
  
  // Headphones settings
  bool headphonesEnabled = true;
  int headphonesVolume = 50;
  String headphonesSoundType = 'click1';

  
  // Lamp settings
  bool lampEnabled = true;
  int lampBrightness = 50;
  String lampMode = 'SWEEP';
  String lampColor = 'WHITE';
  int lampWidth = 14; // Domyślnie 100% (pozycja 14)
  
  // Speed control (from StartStopController)
  int speedStep = 10;
  
  // Session state
  bool isSessionRunning = false; // Stan animacji sesji
  
  // Button press states
  bool _isLimiterPressed = false;
  
  @override
  void initState() {
    super.initState();
    // Initialize AudioService (with error handling to prevent crashes)
    try {
      AudioService().initialize();
    } catch (e) {
      print('Error initializing AudioService: $e');
    }
    
    // Initialize BatteryService (with error handling to prevent crashes)
    try {
      BatteryService().initialize();
    } catch (e) {
      print('Error initializing BatteryService: $e');
    }
    
    // Przywróć stan aplikacji jeśli istnieje (with error handling)
    try {
      _restoreAppState();
    } catch (e) {
      print('Error restoring app state: $e');
    }
    
    // Send initial device states to ESP32 (with error handling)
    try {
      _sendInitialDeviceStates();
    } catch (e) {
      print('Error sending initial device states: $e');
    }
    
    // Show BLE overlay after a short delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          showBleOverlay(context);
        }
      });
    });
  }

  Future<void> _restoreAppState() async {
    try {
      final loaded = await PresetService().loadAppState();
      if (loaded != null && mounted) {
        setState(() {
          // Limiter
          if (!loaded.limiterActive) {
            limiterMode = 0;
          } else if (loaded.setsMode) {
            limiterMode = 2;
          } else {
            limiterMode = 1;
          }
          cyclesLimit = loaded.cyclesLimit;
          minutesLimit = loaded.minutesLimit;
          secondsLimit = loaded.secondsLimit;
          speedStep = loaded.speedStep;
          intensity = loaded.intensity;
          activationTime = loaded.activationTime;
          pulsationType = loaded.pulsationType;
          ledMode = loaded.ledMode;
          lampEnabled = loaded.lampEnabled;
          lampBrightness = loaded.lampBrightness;
          lampMode = loaded.lampMode;
          lampWidth = loaded.lampWidth ?? 14; // Domyślnie 100%
          pulsatorsEnabled = loaded.pulsatorsEnabled;
        });
      }
    } catch (e) {
      print('Error in _restoreAppState: $e');
    }
  }

  Future<void> _saveAppState() async {
    final state = AppState(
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
      lampWidth: lampWidth,
      pulsatorsEnabled: pulsatorsEnabled,
    );
    await PresetService().saveAppState(state);
  }
  
  void _sendInitialDeviceStates() async {
    try {
      // Send initial states to ESP32
      if (pulsatorsEnabled) {
        await BluetoothManager().sendCommand('PULS_ON');
      } else {
        await BluetoothManager().sendCommand('PULS_OFF');
      }
      
      if (lampEnabled) {
        await BluetoothManager().sendCommand('LAMP_ON');
        await BluetoothManager().sendCommand('RANGE=${14 - lampWidth}');
      } else {
        await BluetoothManager().sendCommand('LAMP_OFF');
      }
      
      if (headphonesEnabled) {
        await BluetoothManager().sendCommand('AUDIO=ON');
      } else {
        await BluetoothManager().sendCommand('AUDIO=OFF');
      }
      
      // Update AudioService with headphones state
      await AudioService().updateSettings(
        headphonesEnabled: headphonesEnabled,
        volume: headphonesVolume,
        soundType: headphonesSoundType,
      );
    } catch (e) {
      print('Error in _sendInitialDeviceStates: $e');
    }
  }

  void _onCycleChanged(int value) {
    setState(() {
      currentCycle = value;
    });
    _saveAppState();
  }

  void _onSessionStopped() {
    setState(() {
      currentCycle = 0;
      elapsedSeconds = 0;
      blink = false;
    });
    _saveAppState();
  }

  void _onTimeChanged(int value) {
    setState(() {
      elapsedSeconds = value;
    });
    _saveAppState();
  }

  void _onBlinkChanged(bool value) {
    setState(() {
      blink = value;
    });
    _saveAppState();
  }

  void _onSpeedChanged(int step) {
    setState(() {
      speedStep = step;
    });
    _saveAppState();
  }

  void _onRunningStateChanged(bool isRunning) {
    setState(() {
      isSessionRunning = isRunning;
    });
  }

  Future<bool> _onBeforeStart() async {
    // Sprawdź czy przynajmniej jedno urządzenie jest aktywne
    if (!pulsatorsEnabled && !lampEnabled) {
      // Pokaż komunikat o braku aktywnych urządzeń
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      final isLightMode = themeProvider.isLightMode;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Włącz przynajmniej jedno urządzenie przed uruchomieniem sesji',
            style: TextStyle(
              color: isLightMode ? Colors.black87 : Colors.white,
            ),
          ),
          backgroundColor: Colors.grey[400],
          duration: Duration(seconds: 3),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _onSendDeviceCommands() async {
    // Wysyłaj komendy tylko do aktywnych urządzeń
    if (pulsatorsEnabled) {
      await BluetoothManager().sendCommand('PULS_ON');
    }
    if (lampEnabled) {
      await BluetoothManager().sendCommand('LAMP_ON');
    }
  }

  void _onPresetLoaded(Preset preset) {
    setState(() {
      // Konwertuj stare wartości na nowy format
      if (!preset.limiterActive) {
        limiterMode = 0; // wyłączony
      } else if (preset.setsMode) {
        limiterMode = 2; // tryb cykli
      } else {
        limiterMode = 1; // tryb czasu
      }
      
      cyclesLimit = preset.cyclesLimit;
      minutesLimit = preset.minutesLimit;
      secondsLimit = preset.secondsLimit;
      speedStep = preset.speedStep;
      intensity = preset.intensity;
      activationTime = preset.activationTime;
      pulsationType = preset.pulsationType;
      ledMode = preset.ledMode;
      pulsatorsEnabled = preset.pulsatorsEnabled ?? true; // Zapamiętaj stan pulsatorów z presetu
      
      // Lamp settings (if available in preset)
      lampEnabled = preset.lampEnabled ?? false;
      lampBrightness = preset.lampBrightness ?? 50;
      lampMode = preset.lampMode ?? 'SWEEP';
      lampColor = preset.lampColor ?? 'WHITE';
      lampWidth = preset.lampWidth ?? 14; // Domyślnie 100%
      
      // Headphones settings (if available in preset)
      headphonesEnabled = preset.headphonesEnabled ?? true;
      headphonesVolume = preset.headphonesVolume ?? 50;
      headphonesSoundType = preset.headphonesSoundType ?? 'click1';
      
      // Reset counters when loading preset
      currentCycle = 0;
      elapsedSeconds = 0;
    });
    
    // Update AudioService with headphones settings from preset
    AudioService().updateSettings(
      headphonesEnabled: headphonesEnabled,
      volume: headphonesVolume,
      soundType: headphonesSoundType,
    );
    
    _saveAppState();
    _sendInitialDeviceStates();
  }



  Preset get currentSettings {
    return Preset(
      name: 'Current Settings',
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
      lampWidth: lampWidth, // Dodaj szerokość lampy
      pulsatorsEnabled: pulsatorsEnabled, // Dodaj stan pulsatorów do presetu
      headphonesEnabled: headphonesEnabled, // Dodaj stan słuchawek
      headphonesVolume: headphonesVolume, // Dodaj głośność słuchawek
      headphonesSoundType: headphonesSoundType, // Dodaj typ dźwięku słuchawek
    );
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get totalTimeSeconds => minutesLimit * 60 + secondsLimit;

  // Funkcja do określania ikony limitera
  IconData _getLimiterIcon() {
    switch (limiterMode) {
      case 0: return Icons.block; // wyłączony
      case 1: return Icons.access_alarms; // tryb czasu
      case 2: return Icons.repeat; // tryb cykli
      default: return Icons.repeat;
    }
  }

  // Gettery dla kompatybilności
  bool get limiterActive => limiterMode > 0;
  bool get setsMode => limiterMode == 2;

  Widget _buildSettingsButton({
    IconData? icon,
    String? imagePath,
    required VoidCallback onPressed,
    VoidCallback? onLongPress, // Opcjonalne - jeśli nie podane, używa onPressed
    bool? isConnected,
    int? batteryLevel,
    Color? batteryColor,
    bool? isActive,
    bool isBlocked = false, // Czy klawisz jest zablokowany podczas animacji
    bool isSettingsButton = false, // Czy to przycisk ustawień/zasilania (true) czy urządzenia (false)
  }) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        Color iconColor = themeProvider.isLightMode ? Colors.black87 : Colors.white;
        Color? imageColor; // Kolor dla obrazka

        // Jeśli klawisz jest zablokowany podczas animacji, użyj wyszarzonego
        if (isBlocked) {
          iconColor = themeProvider.isLightMode ? Colors.grey[600]! : Colors.grey[600]!;
          imageColor = themeProvider.isLightMode ? Colors.grey[600]! : Colors.grey[600]!;
        }
        // Jeśli przycisk jest nieaktywny, użyj wyszarzonego
        else if (isActive == false) {
          iconColor = themeProvider.isLightMode ? Colors.grey[500]! : Colors.grey[700]!;
          imageColor = themeProvider.isLightMode ? Colors.grey[500]! : Colors.grey[700]!;
        }
        // Jeśli połączenie nie jest aktywne, użyj czerwonego
        else if (isConnected != null && !isConnected) {
          iconColor = Colors.white;
          imageColor = Colors.white;
        }

        // Dla jasnego motywu używamy ElevatedButton z gradientem
        if (themeProvider.isLightMode) {
          return ElevatedButton(
            onPressed: () async {
              await HapticService.lightImpact();
              onPressed();
            },
            onLongPress: () async {
              await HapticService.heavyImpact();
              (onLongPress ?? onPressed)();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: iconColor,
              elevation: 0,
              shadowColor: Colors.transparent,
              padding: EdgeInsets.zero,
              minimumSize: const Size(40, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isActive == true 
                    ? Colors.grey[800]!.withOpacity(0.8)
                    : Colors.grey[300]!.withOpacity(0.8),
                  width: isActive == true ? 2 : 1,
                ),
              ),
            ),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isActive == true
                    ? [Colors.grey[200]!, Colors.grey[300]!, Colors.grey[400]!]
                    : [Colors.grey[200]!, Colors.grey[300]!, Colors.grey[400]!],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isActive == true
                    ? Colors.grey[800]!.withOpacity(0.6)
                    : Colors.grey[400]!.withOpacity(0.6),
                  width: 1.5,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: imagePath != null
                      ? ColorFiltered(
                          colorFilter: imageColor != null 
                            ? ColorFilter.mode(imageColor, BlendMode.srcIn)
                            : ColorFilter.mode(iconColor, BlendMode.srcIn),
                          child: Image.asset(
                            imagePath,
                            width: 24,
                            height: 24,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.error, color: Colors.red, size: 24);
                            },
                          ),
                        )
                      : Icon(
                          icon,
                          color: iconColor,
                          size: 24,
                        ),
                  ),
                  if (batteryLevel != null && batteryColor != null)
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Icon(
                        BatteryService().getBatteryIcon(batteryLevel),
                        color: batteryColor,
                        size: 16,
                      ),
                    ),
                ],
              ),
            ),
          );
        } else {
          // Dla ciemnego motywu używamy stylu z ekranu ustawień pulsatora
          Color backgroundColor = Colors.grey[850]!;
          Color borderColor = Colors.transparent;
          List<BoxShadow>? boxShadow;

          // Jeśli klawisz jest zablokowany podczas animacji, użyj wyszarzonego
          if (isBlocked) {
            backgroundColor = Colors.grey[850]!.withOpacity(0.5);
            iconColor = Colors.grey[600]!;
            imageColor = Colors.grey[600]!;
          }
          // Jeśli przycisk jest nieaktywny, użyj wyszarzonego
          else if (isActive == false) {
            backgroundColor = Colors.grey[850]!.withOpacity(0.3);
            iconColor = Colors.grey[700]!;
            imageColor = Colors.grey[700]!;
            borderColor = Colors.grey[700]!; // Jasno szara obwódka jak kolor ikony
          }
          // Jeśli przycisk jest aktywny
          else if (isActive == true) {
            backgroundColor = Colors.grey[700]!; // Jaśniejsze tło jak na ekranie ustawień
            
            // Dla przycisków ustawień/zasilania: szara obwódka bez cienia
            if (isSettingsButton) {
              borderColor = Colors.grey[700]!; // Szara obwódka bez cienia
              boxShadow = null; // Usunięcie cienia
            }
            // Dla przycisków urządzeń: biała obwódka z cieniem
            else {
              borderColor = Colors.white; // Biała obwódka
              boxShadow = [
                BoxShadow(
                  color: Colors.white.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ];
            }
          }
          // Jeśli połączenie nie jest aktywne, użyj czerwonego
          else if (isConnected != null && !isConnected) {
            backgroundColor = const Color(0xFF8B0000);
          }

          return GestureDetector(
            onTap: () async {
              await HapticService.lightImpact();
              onPressed();
            },
            onLongPress: () async {
              await HapticService.heavyImpact();
              (onLongPress ?? onPressed)();
            },
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: borderColor,
                  width: 2,
                ),
                boxShadow: boxShadow,
              ),
              child: Stack(
                children: [
                  Center(
                    child: imagePath != null
                      ? ColorFiltered(
                          colorFilter: imageColor != null 
                            ? ColorFilter.mode(imageColor, BlendMode.srcIn)
                            : ColorFilter.mode(iconColor, BlendMode.srcIn),
                          child: Image.asset(
                            imagePath,
                            width: 24,
                            height: 24,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.error, color: Colors.red, size: 24);
                            },
                          ),
                        )
                      : Icon(
                          icon,
                          color: iconColor,
                          size: 24,
                        ),
                  ),
                  if (batteryLevel != null && batteryColor != null)
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Icon(
                        BatteryService().getBatteryIcon(batteryLevel),
                        color: batteryColor,
                        size: 16,
                      ),
                    ),
                ],
              ),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalTimeSeconds = minutesLimit * 60 + secondsLimit;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // SB - Status Bar (pasek statusu)
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Container(
                  color: themeProvider.isLightMode ? const Color(0xFFF4F4EE) : Theme.of(context).cardColor,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(Translations.tr('app_title'), style: Theme.of(context).textTheme.bodyLarge),
                      Row(
                        children: [
                          // Dynamiczna ikona baterii z napięciem
                          StreamBuilder<int?>(
                            stream: BatteryService().batteryLevelStream,
                            builder: (context, snapshot) {
                              final batteryLevel = snapshot.data;
                              final isCharging = BatteryService().isCharging;
                              final voltage = BatteryService().currentVoltage;
                              final batteryIcon = BatteryService().getBatteryIcon(batteryLevel, isCharging: isCharging);
                              final batteryColor = BatteryService().getBatteryColor(voltage: voltage, isCharging: isCharging);
                              
                              return Row(
                                children: [
                                  Icon(batteryIcon, color: themeProvider.isLightMode ? (isCharging == true ? Colors.orange : batteryColor) : batteryColor, size: 20),
                                  const SizedBox(width: 4),
                                  Text(
                                    batteryLevel != null ? '${batteryLevel}%' : '--',
                                    style: TextStyle(
                                      color: themeProvider.isLightMode ? (isCharging == true ? Colors.orange : batteryColor) : batteryColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),

                          // Dynamiczna ikona Bluetooth
                          StreamBuilder<bool>(
                            stream: BluetoothManager().connectionStatusStream,
                            builder: (context, snapshot) {
                              final isConnected = snapshot.data ?? false;
                              return Icon(
                                isConnected ? Icons.bluetooth_connected : Icons.bluetooth_searching,
                                color: isConnected ? Colors.green : Colors.orange,
                                size: 20,
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            // SP - Settings Panel (panel ustawień/ikon)
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Container(
                  color: themeProvider.isLightMode ? const Color(0xFFF4F4EE) : Theme.of(context).cardColor,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          StreamBuilder<int?>(
                            stream: BatteryService().batteryLevelStream,
                            builder: (context, snapshot) {
                              final batteryLevel = snapshot.data;
                              final batteryColor = BatteryService().getBatteryColor(level: batteryLevel);
                              return _buildSettingsButton(
                                icon: Icons.waving_hand,
                                onPressed: isSessionRunning ? () {
                                  // Blokuj podczas animacji - pokaż komunikat
                                  final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                                  final isLightMode = themeProvider.isLightMode;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Nie można zmieniać ustawień podczas sesji',
                                        style: TextStyle(
                                          color: isLightMode ? Colors.black87 : Colors.white,
                                        ),
                                      ),
                                      backgroundColor: Colors.grey[400],
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                } : () async {
                                  // Otwórz ustawienia pulsatorów
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PulsatorSettingsScreen(
                                        initialIntensity: intensity,
                                        initialActivationTime: activationTime,
                                        initialType: pulsationType,
                                        initialPulsatorsEnabled: pulsatorsEnabled,
                                        onPulsatorsStateChanged: (bool enabled) {
                                          // Aktualizuj stan w tle na ekranie głównym
                                          setState(() {
                                            pulsatorsEnabled = enabled;
                                          });
                                        },
                                      ),
                                    ),
                                  );
                                  if (result != null && result is Map) {
                                    setState(() {
                                      intensity = result['intensity'] ?? 100;
                                      activationTime = result['activationTime'] ?? 100;
                                      pulsationType = result['type'] ?? 'S';
                                      ledMode = result['ledMode'] ?? 'SYNC';
                                      pulsatorsEnabled = result['pulsatorsEnabled'] ?? true;
                                    });
                                    
                                    // Send pulsators state to ESP32 when returning from settings
                                    if (pulsatorsEnabled) {
                                      await BluetoothManager().sendCommand('PULS_ON');
                                    } else {
                                      await BluetoothManager().sendCommand('PULS_OFF');
                                    }
                                  }
                                },
                                batteryLevel: batteryLevel,
                                batteryColor: batteryColor,
                                isActive: pulsatorsEnabled,
                                isBlocked: isSessionRunning,
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          _buildSettingsButton(
                            icon: Icons.headphones,
                            onPressed: isSessionRunning ? () {
                              // Blokuj podczas animacji - pokaż komunikat
                              final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                              final isLightMode = themeProvider.isLightMode;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Nie można zmieniać ustawień podczas sesji',
                                    style: TextStyle(
                                      color: isLightMode ? Colors.black87 : Colors.white,
                                    ),
                                  ),
                                  backgroundColor: Colors.grey[400],
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            } : () async {
                              // Otwórz ustawienia słuchawek
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => HeadphonesSettingsScreen(
                                    initialHeadphonesEnabled: headphonesEnabled,
                                    initialVolume: headphonesVolume,
                                    initialSoundType: headphonesSoundType,
                                  ),
                                ),
                              );
                              if (result != null && result is Map) {
                                setState(() {
                                  headphonesEnabled = result['headphonesEnabled'] ?? false;
                                  headphonesVolume = result['volume'] ?? 50;
                                  headphonesSoundType = result['soundType'] ?? 'click1';
                                });
                                
                                // Update AudioService immediately to prevent sound playback
                                await AudioService().updateSettings(
                                  headphonesEnabled: headphonesEnabled,
                                  volume: headphonesVolume,
                                  soundType: headphonesSoundType,
                                );
                                
                                // Send headphones state to ESP32 when returning from settings
                                if (headphonesEnabled) {
                                  await BluetoothManager().sendCommand('AUDIO=ON');
                                } else {
                                  await BluetoothManager().sendCommand('AUDIO=OFF');
                                }
                              }
                            },
                            isActive: headphonesEnabled,
                            isBlocked: isSessionRunning,
                          ),
                          const SizedBox(width: 8),
                          _buildSettingsButton(
                            imagePath: 'assets/images/led_lamp.png',
                            onPressed: isSessionRunning ? () {
                              // Blokuj podczas animacji - pokaż komunikat
                              final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                              final isLightMode = themeProvider.isLightMode;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Nie można zmieniać ustawień podczas sesji',
                                    style: TextStyle(
                                      color: isLightMode ? Colors.black87 : Colors.white,
                                    ),
                                  ),
                                  backgroundColor: Colors.grey[400],
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            } : () async {
                              // Otwórz ustawienia lampy
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LampSettingsScreen(
                                    initialLampEnabled: lampEnabled,
                                    initialBrightness: lampBrightness,
                                    initialMode: lampMode,
                                    initialColor: lampColor,
                                    initialLampWidth: lampWidth,
                                    onLampStateChanged: (bool enabled) {
                                      // Aktualizuj stan w tle na ekranie głównym
                                      setState(() {
                                        lampEnabled = enabled;
                                      });
                                    },
                                  ),
                                ),
                              );
                              if (result != null && result is Map) {
                                setState(() {
                                  lampEnabled = result['lampEnabled'] ?? false;
                                  lampBrightness = result['brightness'] ?? 50;
                                  lampMode = result['mode'] ?? 'SWEEP';
                                  lampColor = result['color'] ?? 'WHITE';
                                  lampWidth = result['lampWidth'] ?? 14;
                                });
                                
                                // Send lamp state to ESP32 when returning from settings
                                if (lampEnabled) {
                                  await BluetoothManager().sendCommand('LAMP_ON');
                                } else {
                                  await BluetoothManager().sendCommand('LAMP_OFF');
                                }
                              }
                            },
                            isActive: lampEnabled,
                            isBlocked: isSessionRunning,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // Klawisz ustawienia
                          _buildSettingsButton(
                            icon: Icons.settings,
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsScreen(),
                                ),
                              );
                              // Odśwież ekran po powrocie z ustawień
                              setState(() {});
                            },
                            onLongPress: () async {
                              await HapticService.heavyImpact();
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SettingsScreen(),
                                ),
                              );
                              // Odśwież ekran po powrocie z ustawień
                              setState(() {});
                            },
                            isActive: true, // Aktywny przycisk - jaśniejsze tło w ciemnym motywie
                            isSettingsButton: true, // To jest przycisk ustawień - szara obwódka bez cienia
                          ),
                          const SizedBox(width: 8),
                          // Klawisz power
                          _buildSettingsButton(
                            icon: Icons.power_settings_new,
                            onPressed: () async {
                              await HapticService.lightImpact();
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text(Translations.tr('power_off_title', {'default': 'Wyłącz kontroler'})),
                                  content: Text(Translations.tr('power_off_message', {'default': 'Czy na pewno chcesz wyłączyć kontroler?'})),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: Text(Translations.tr('cancel')),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: Text(Translations.tr('ok')),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                await BluetoothManager().sendCommand('SLEEP');
                                await Future.delayed(const Duration(milliseconds: 400));
                                // Zamknij aplikację
                                SystemNavigator.pop();
                              }
                            },
                            onLongPress: () async {
                              await HapticService.heavyImpact();
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text(Translations.tr('power_off_title', {'default': 'Wyłącz kontroler'})),
                                  content: Text(Translations.tr('power_off_message', {'default': 'Czy na pewno chcesz wyłączyć kontroler?'})),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: Text(Translations.tr('cancel')),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: Text(Translations.tr('ok')),
                                    ),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                await BluetoothManager().sendCommand('SLEEP');
                                await Future.delayed(const Duration(milliseconds: 400));
                                SystemNavigator.pop();
                              }
                            },
                            isActive: true, // Aktywny przycisk - jaśniejsze tło w ciemnym motywie
                            isSettingsButton: true, // To jest przycisk zasilania - szara obwódka bez cienia
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 2),
            // BS - BLE Status (status BLE) - między SP a CC
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Container(
                  width: double.infinity,
                  height: 60, // Zmniejszona wysokość
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: themeProvider.isLightMode ? const Color(0xFFF4F4EE) : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: StreamBuilder<bool?>(
                    stream: BatteryService().chargingStatusStream,
                    builder: (context, chargingSnapshot) {
                      final isCharging = chargingSnapshot.data;
                      
                      // Jeśli ładowanie jest aktywne, wyświetl komunikat
                      if (isCharging == true) {
                        return Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.battery_charging_full,
                                color: themeProvider.isLightMode ? Colors.black87 : Colors.orange,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Podłączone ładowanie baterii',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.orange,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }
                      
                      // Jeśli nie ładowanie (false) lub brak danych (null), wyświetl normalny status BLE
                      return StreamBuilder<String>(
                        stream: BluetoothManager().deviceStatusStream,
                        builder: (context, snapshot) {
                          final status = snapshot.data ?? 'Szukam kontrolera...';
                          
                          // Dynamiczny kolor w zależności od statusu
                          Color textColor;
                          if (status.contains('Szukam kontrolera') || status.contains('Łączenie')) {
                            textColor = themeProvider.isLightMode ? const Color(0xFFFF8C00) : Colors.yellow;
                          } else if (status.contains('Nie znaleziono kontrolera') || status.contains('Błąd') || 
                                   status.contains('Rozłączono') || status.contains('Kontroler rozłączony')) {
                            textColor = Colors.red;
                          } else if (status.contains('Połączono') || status.contains('Połączony')) {
                            textColor = Colors.green;
                          } else {
                            textColor = Colors.white70;
                          }
                          
                          // Sprawdź czy to "Szukam kontrolera..." - dodaj kółko
                          if (status.contains('Szukam kontrolera')) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(textColor),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            );
                          }
                          
                          // Uproszczona logika - sprawdź długość tekstu
                          if (status.length <= 30) {
                            // Krótki tekst - użyj zwykłego Text
                            return Text(
                              status,
                              style: TextStyle(
                                fontSize: 14,
                                color: textColor,
                              ),
                              textAlign: TextAlign.center,
                            );
                          } else {
                            // Długi tekst - użyj Marquee
                            return Marquee(
                              text: status,
                              style: TextStyle(
                                fontSize: 14,
                                color: textColor,
                              ),
                              scrollAxis: Axis.horizontal,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              blankSpace: 50.0,
                              velocity: 45.0,
                              pauseAfterRound: const Duration(seconds: 1),
                              startPadding: 10.0,
                              accelerationDuration: const Duration(seconds: 1),
                              accelerationCurve: Curves.linear,
                              decelerationDuration: const Duration(milliseconds: 500),
                              decelerationCurve: Curves.easeOut,
                            );
                          }
                        },
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 2),
            // CC - Counter Container (kontener licznika)
            Expanded(
              flex: 1, // Połowa przestrzeni - równy podział z CP
              child: Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: themeProvider.isLightMode ? const Color(0xFFF4F4EE) : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: Consumer<ThemeProvider>(
                              builder: (context, themeProvider, child) {
                                Color iconColor = themeProvider.isLightMode ? Colors.black87 : Colors.white;
                                return GestureDetector(
                                  onTapDown: (_) {
                                    setState(() {
                                      _isLimiterPressed = true;
                                    });
                                  },
                                  onTapUp: (_) {
                                    setState(() {
                                      _isLimiterPressed = false;
                                    });
                                  },
                                  onTapCancel: () {
                                    setState(() {
                                      _isLimiterPressed = false;
                                    });
                                  },
                                  onTap: () async {
                                    await HapticService.lightImpact();
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => LimiterSettingsScreen(
                                          initialCycles: cyclesLimit,
                                          initialMinutes: minutesLimit,
                                          initialSeconds: secondsLimit,
                                          initialActive: limiterActive,
                                          initialSetsMode: setsMode,
                                        ),
                                      ),
                                    );
                                    if (result != null && result is Map) {
                                      setState(() {
                                        bool active = result['active'] ?? true;
                                        bool setsMode = result['mode'] == 'sets';
                                        if (!active) {
                                          limiterMode = 0;
                                        } else if (setsMode) {
                                          limiterMode = 2;
                                        } else {
                                          limiterMode = 1;
                                        }
                                        if (setsMode) {
                                          cyclesLimit = result['cycles'] ?? 0;
                                          currentCycle = 0;
                                        } else {
                                          minutesLimit = result['minutes'] ?? 0;
                                          secondsLimit = result['seconds'] ?? 0;
                                          elapsedSeconds = 0;
                                        }
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: themeProvider.isLightMode
                                          ? [Colors.grey[200]!, Colors.grey[300]!, Colors.grey[400]!]
                                          : [Colors.grey[600]!, Colors.grey[700]!, Colors.grey[800]!],
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: themeProvider.isLightMode
                                          ? Colors.grey[400]!.withOpacity(0.6)
                                          : Colors.grey[500]!.withOpacity(0.6),
                                        width: 1.5,
                                      ),
                                      boxShadow: _isLimiterPressed ? [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.8),
                                          blurRadius: 12,
                                          spreadRadius: 3,
                                        ),
                                      ] : null,
                                    ),
                                    child: Icon(_getLimiterIcon(), color: iconColor, size: 24),
                                  ),
                                );
                              },
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: limiterActive
                                ? (setsMode
                                    ? RichText(
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: blink ? '' : currentCycle.toString().padLeft(3, '0'),
                                              style: TextStyle(
                                                fontSize: 72,
                                                color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            TextSpan(
                                              text: blink ? '' : ' /${cyclesLimit.toString().padLeft(3, '0')}',
                                              style: TextStyle(
                                                fontSize: 24,
                                                color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : RichText(
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: blink ? '' : _formatTime(elapsedSeconds),
                                              style: TextStyle(fontSize: 72, color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white),
                                            ),
                                            TextSpan(
                                              text: blink ? '' : '/${_formatTime(totalTimeSeconds)}',
                                              style: TextStyle(fontSize: 24, color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white),
                                            ),
                                          ],
                                        ),
                                      ))
                                : RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: blink ? '' : _formatTime(elapsedSeconds),
                                          style: TextStyle(fontSize: 72, color: themeProvider.isLightMode ? Colors.grey[600] : Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 2),
            // CP - Control Panel (panel kontrolny START/STOP)
            Expanded(
              flex: 1, // Połowa przestrzeni - równy podział z CC
              child: Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: themeProvider.isLightMode ? const Color(0xFFF4F4EE) : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: StartStopController(
                      cyclesLimit: (!limiterActive || !setsMode) ? 0 : cyclesLimit,
                      onCycleChanged: _onCycleChanged,
                      onSessionStopped: _onSessionStopped,
                      onTimeChanged: _onTimeChanged,
                      timeLimitSeconds: (!limiterActive || setsMode) ? null : totalTimeSeconds,
                      onBlinkChanged: _onBlinkChanged,
                      initialSpeedStep: speedStep,
                      onSpeedChanged: _onSpeedChanged,
                      onRunningStateChanged: _onRunningStateChanged,
                      onBeforeStart: _onBeforeStart,
                      onSendDeviceCommands: _onSendDeviceCommands,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 2),
            // PR - Presets Container (kontener presetów) - tylko PR pozostał
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: themeProvider.isLightMode ? const Color(0xFFF4F4EE) : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: PresetButtons(
                    onPresetLoaded: _onPresetLoaded,
                    currentSettings: currentSettings,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
} 