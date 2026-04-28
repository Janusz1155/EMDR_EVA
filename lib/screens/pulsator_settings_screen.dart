import 'package:flutter/material.dart';
import 'package:numberpicker/numberpicker.dart';
import '../utils/translations.dart';

import '../services/bluetooth_service.dart';
import '../services/haptic_service.dart';
import '../services/theme_provider.dart';
import 'package:provider/provider.dart';

// Niestandardowy kształt kreski dla slidera
class RectangularSliderThumbShape extends SliderComponentShape {
  final double enabledThumbRadius;
  final double? pressedElevation;

  const RectangularSliderThumbShape({
    required this.enabledThumbRadius,
    this.pressedElevation,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(enabledThumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final Tween<double> radiusTween = Tween<double>(
      begin: enabledThumbRadius - 4,
      end: enabledThumbRadius,
    );

    final double radius = radiusTween.evaluate(enableAnimation);

    final Tween<double> elevationTween = Tween<double>(
      begin: 4,
      end: pressedElevation ?? 8,
    );

    final double evaluatedElevation = elevationTween.evaluate(activationAnimation);

    // Rysuj prostokątną kreskę z cieniowaniem
    final Rect rect = Rect.fromCenter(
      center: center,
      width: 12,
      height: 24,
    );

    // Cień
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.translate(1, 1), // Przesunięcie dla cienia
        const Radius.circular(4),
      ),
      shadowPaint,
    );

    // Główny prostokąt
    final Paint paint = Paint()
      ..color = Colors.grey[600]!
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      paint,
    );

    // Dodaj jasny pasek na górze dla efektu 3D
    final Paint highlightPaint = Paint()
      ..color = Colors.grey[400]!
      ..style = PaintingStyle.fill;

    final Rect highlightRect = Rect.fromLTWH(
      rect.left,
      rect.top,
      rect.width,
      4,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(highlightRect, const Radius.circular(2)),
      highlightPaint,
    );
  }
}

class PulsatorSettingsScreen extends StatefulWidget {
  final int initialIntensity;
  final int initialActivationTime;
  final String initialType;
  final bool initialPulsatorsEnabled; // Dodajemy parametr dla stanu pulsatorów
  final Function(bool)? onPulsatorsStateChanged; // Callback dla aktualizacji stanu w tle
  
  const PulsatorSettingsScreen({
    super.key,
    this.initialIntensity = 100,
    this.initialActivationTime = 100,
    this.initialType = 'S',
    this.initialPulsatorsEnabled = true, // Domyślnie włączone
    this.onPulsatorsStateChanged,
  });

  @override
  State<PulsatorSettingsScreen> createState() => _PulsatorSettingsScreenState();
}

class _PulsatorSettingsScreenState extends State<PulsatorSettingsScreen> {
  static const int minIntensity = 10;
  static const int maxIntensity = 100;
  static const int intensitySteps = 10;
  int currentIntensityStep = 9; // 100% = step 9
  
  static const int minAct = 50;
  static const int maxAct = 500;
  static const int actSteps = 10;
  int currentActStep = 1; // 100ms = step 1
  
  String pulsationType = 'S';
  String ledMode = 'SYNC'; // ON, OFF, SYNC
  bool pulsatorsEnabled = true; // Nowy stan dla wyłącznika pulsatorów
  bool _isOkPressed = false;
  
  final List<String> pulsationTypes = [
    'S',
    'XL'
  ];
  
  final List<String> ledModes = [
    'ON',
    'OFF', 
    'SYNC'
  ];

  @override
  void initState() {
    super.initState();
    // Convert initial values to steps
    currentIntensityStep = ((widget.initialIntensity - minIntensity) * (intensitySteps - 1) ~/ (maxIntensity - minIntensity)).clamp(0, intensitySteps - 1);
    currentActStep = ((widget.initialActivationTime - minAct) * (actSteps - 1) ~/ (maxAct - minAct)).clamp(0, actSteps - 1);
    pulsationType = widget.initialType;
    ledMode = 'SYNC'; // Domyślnie synchronizacja z silnikami
    pulsatorsEnabled = widget.initialPulsatorsEnabled; // Inicjalizuj z przekazanego parametru
    
    print('PulsatorSettingsScreen: initState - initialPulsatorsEnabled: ${widget.initialPulsatorsEnabled}, pulsatorsEnabled: $pulsatorsEnabled');
    
    // Start pulsators with default PER=1000 when entering screen
    _startPulsators();
  }
  
  @override
  void dispose() {
    super.dispose();
  }
  
  Future<void> _startPulsators() async {
    // Turn off other devices first
    await BluetoothManager().sendCommand('LAMP_OFF');
    await BluetoothManager().sendCommand('AUDIO=OFF');
    
    // Enter setup mode for pulsators
    await BluetoothManager().sendCommand('PER=1000');
    await BluetoothManager().sendCommand('PULS_SET');
    
    // Send pulsators state zgodnie z aktualnym stanem z ekranu głównego
    if (pulsatorsEnabled) {
      await BluetoothManager().sendCommand('PULS_ON');
    } else {
      await BluetoothManager().sendCommand('PULS_OFF');
    }
    // Send default LED mode (SYNC) - only for pulsators, not lamp
    await _sendLedCommand('SYNC');
  }
   
  Future<void> _stopPulsators() async {
    // Exit setup mode and stop pulsators
    await BluetoothManager().sendCommand('STOP');
  }
  
  void _togglePulsators(bool enabled) async {
    print('PulsatorSettingsScreen: _togglePulsators - changing from $pulsatorsEnabled to $enabled');
    setState(() {
      pulsatorsEnabled = enabled;
    });
    
    // Wywołaj callback dla aktualizacji stanu w tle na ekranie głównym
    if (widget.onPulsatorsStateChanged != null) {
      widget.onPulsatorsStateChanged!(enabled);
    }
    
    if (enabled) {
      await BluetoothManager().sendCommand('PULS_ON');
    } else {
      await BluetoothManager().sendCommand('PULS_OFF');
    }
  }
  
  Future<void> _sendLedCommand(String mode) async {
    // Send LED control command
    await BluetoothManager().sendCommand('PULS_LED=$mode');
  }

  int get currentIntensity => minIntensity + ((maxIntensity - minIntensity) * currentIntensityStep ~/ (intensitySteps - 1));
  int get currentActivationTime => minAct + ((maxAct - minAct) * currentActStep ~/ (actSteps - 1));

  void _changeIntensityStep(int delta) {
    setState(() {
      currentIntensityStep = (currentIntensityStep + delta).clamp(0, intensitySteps - 1);
    });
    
    // Send intensity command via BLE
    BluetoothManager().sendIntensity(currentIntensity);
  }

  void _changeActStep(int delta) {
    setState(() {
      currentActStep = (currentActStep + delta).clamp(0, actSteps - 1);
    });
    
    // Send activation time command via BLE
    BluetoothManager().sendActivationTime(currentActivationTime);
  }

  Future<void> _handleBackButton() async {
    print('PulsatorSettingsScreen: _handleBackButton - saving changes');
    print('  intensity: $currentIntensity');
    print('  activationTime: $currentActivationTime');
    print('  type: $pulsationType');
    print('  ledMode: $ledMode');
    print('  pulsatorsEnabled: $pulsatorsEnabled');
    
    // Wyślij STOP przed wyjściem z trybu ustawczego
    await BluetoothManager().sendStopCommand();
    // Zwróć dane tak jak przycisk OK
    Navigator.pop(context, {
      'intensity': currentIntensity,
      'activationTime': currentActivationTime,
      'type': pulsationType,
      'ledMode': ledMode,
      'pulsatorsEnabled': pulsatorsEnabled,
    });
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
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              backgroundColor: Theme.of(context).cardColor,
              title: Text(
                Translations.tr('pulsator_settings'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              iconTheme: IconThemeData(color: Theme.of(context).iconTheme.color),
            ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PULSATORS ENABLE/DISABLE SECTION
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
                                                     Text(
                             pulsatorsEnabled ? 'Pulsatory włączone' : 'Pulsatory wyłączone',
                             style: TextStyle(
                               color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                             ),
                           ),
                          Transform.scale(
                            scale: 0.8,
                            child: Consumer<ThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return Switch(
                                  value: pulsatorsEnabled,
                                  onChanged: (value) async {
                                    // Haptic feedback for switch
                                    await HapticService.switchImpact();
                                    
                                    _togglePulsators(value);
                                  },
                                  activeColor: themeProvider.isLightMode 
                                    ? const Color(0xFF314478) 
                                    : Colors.teal,
                                  activeTrackColor: themeProvider.isLightMode 
                                    ? const Color(0xFF314478).withOpacity(0.3) 
                                    : Colors.teal.withOpacity(0.3),
                                  inactiveThumbColor: Colors.grey[400],
                                  inactiveTrackColor: Colors.grey[700],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 2),
                  
                  // INTENSITY SECTION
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
                             Translations.tr('intensity_label'),
                             style: TextStyle(
                               color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                             ),
                           ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Consumer<ThemeProvider>(
                                  builder: (context, themeProvider, child) {
                                    return SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        thumbShape: themeProvider.isLightMode 
                                          ? null 
                                          : const RectangularSliderThumbShape(enabledThumbRadius: 12),
                                        overlayShape: themeProvider.isLightMode 
                                          ? null 
                                          : const RoundSliderOverlayShape(overlayRadius: 16),
                                        activeTrackColor: themeProvider.isLightMode 
                                          ? const Color(0xFF314478) 
                                          : Colors.teal,
                                        inactiveTrackColor: themeProvider.isLightMode 
                                          ? const Color(0xFF314478).withOpacity(0.3) 
                                          : Colors.white54,
                                        thumbColor: themeProvider.isLightMode 
                                          ? const Color(0xFF314478) 
                                          : Colors.white,
                                        overlayColor: themeProvider.isLightMode 
                                          ? const Color(0xFF314478).withOpacity(0.2) 
                                          : Colors.white24,
                                      ),
                                      child: Slider(
                                        value: currentIntensityStep.toDouble(),
                                        min: 0,
                                        max: (intensitySteps - 1).toDouble(),
                                        divisions: intensitySteps - 1,
                                        onChangeStart: (v) async {
                                          await HapticService.sliderImpact();
                                        },
                                        onChanged: (v) {
                                         final delta = v.round() - currentIntensityStep;
                                         _changeIntensityStep(delta);
                                       },
                                        onChangeEnd: (v) async {
                                          await HapticService.sliderImpact();
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                width: 60,
                                height: 48,
                                alignment: Alignment.center,
                                                                 child: Text(
                                   '${currentIntensity}%',
                                   style: TextStyle(
                                     color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                                     fontSize: 16,
                                   ),
                                 ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 2),
                  
                  // ACTIVATION TIME SECTION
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
                             Translations.tr('activation_time_label'),
                             style: TextStyle(
                               color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                             ),
                           ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Consumer<ThemeProvider>(
                                  builder: (context, themeProvider, child) {
                                    return SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        thumbShape: themeProvider.isLightMode 
                                          ? null 
                                          : const RectangularSliderThumbShape(enabledThumbRadius: 12),
                                        overlayShape: themeProvider.isLightMode 
                                          ? null 
                                          : const RoundSliderOverlayShape(overlayRadius: 16),
                                        activeTrackColor: themeProvider.isLightMode 
                                          ? const Color(0xFF314478) 
                                          : Colors.teal,
                                        inactiveTrackColor: themeProvider.isLightMode 
                                          ? const Color(0xFF314478).withOpacity(0.3) 
                                          : Colors.white54,
                                        thumbColor: themeProvider.isLightMode 
                                          ? const Color(0xFF314478) 
                                          : Colors.white,
                                        overlayColor: themeProvider.isLightMode 
                                          ? const Color(0xFF314478).withOpacity(0.2) 
                                          : Colors.white24,
                                      ),
                                      child: Slider(
                                        value: currentActStep.toDouble(),
                                        min: 0,
                                        max: (actSteps - 1).toDouble(),
                                        divisions: actSteps - 1,
                                        onChangeStart: (v) async {
                                          await HapticService.sliderImpact();
                                        },
                                        onChanged: (v) {
                                         final delta = v.round() - currentActStep;
                                         _changeActStep(delta);
                                       },
                                        onChangeEnd: (v) async {
                                          await HapticService.sliderImpact();
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                width: 60,
                                height: 48,
                                alignment: Alignment.center,
                                                                 child: Text(
                                   '${currentActivationTime}ms',
                                   style: TextStyle(
                                     color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                                     fontSize: 16,
                                     fontWeight: FontWeight.bold,
                                   ),
                                 ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 2),
                  
                  // PULSATION TYPE SECTION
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
                                                     Text(
                             Translations.tr('pulsation_type_label'),
                             style: TextStyle(
                               color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                             ),
                           ),
                          Row(
                            children: [
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTap: () async {
                                      await HapticService.lightImpact();
                                      setState(() => pulsationType = 'S');
                                      // Send pulsation type command via BLE
                                      BluetoothManager().sendPulsationType('S');
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: pulsationType == 'S' ? Colors.white : Colors.transparent,
                                          width: 2,
                                        ),
                                                                                 boxShadow: [
                                           BoxShadow(
                                             color: Colors.black.withOpacity(0.3),
                                             blurRadius: 4,
                                             offset: const Offset(0, 2),
                                           ),
                                           if (pulsationType == 'S' && !themeProvider.isLightMode) ...[
                                             BoxShadow(
                                               color: Colors.white.withOpacity(0.5),
                                               blurRadius: 8,
                                               spreadRadius: 2,
                                             ),
                                           ],
                                           if (pulsationType == 'S' && themeProvider.isLightMode) ...[
                                             BoxShadow(
                                               color: Colors.grey[600]!.withOpacity(0.8),
                                               blurRadius: 12,
                                               spreadRadius: 4,
                                             ),
                                           ],
                                         ],
                                      ),
                                                                             child: Icon(
                                         Icons.sports_mma,
                                         color: pulsationType == 'S' ? Colors.white : Colors.grey[400],
                                         size: 24,
                                       ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 12),
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTap: () async {
                                      await HapticService.lightImpact();
                                      setState(() => pulsationType = 'XL');
                                      // Send pulsation type command via BLE
                                      BluetoothManager().sendPulsationType('XL');
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: pulsationType == 'XL' ? Colors.white : Colors.transparent,
                                          width: 2,
                                        ),
                                                                                 boxShadow: [
                                           BoxShadow(
                                             color: Colors.black.withOpacity(0.3),
                                             blurRadius: 4,
                                             offset: const Offset(0, 2),
                                           ),
                                           if (pulsationType == 'XL' && !themeProvider.isLightMode) ...[
                                             BoxShadow(
                                               color: Colors.white.withOpacity(0.5),
                                               blurRadius: 8,
                                               spreadRadius: 2,
                                             ),
                                           ],
                                           if (pulsationType == 'XL' && themeProvider.isLightMode) ...[
                                             BoxShadow(
                                               color: Colors.grey[600]!.withOpacity(0.8),
                                               blurRadius: 12,
                                               spreadRadius: 4,
                                             ),
                                           ],
                                         ],
                                      ),
                                                                             child: Icon(
                                         Icons.sports_mma,
                                         color: pulsationType == 'XL' ? Colors.white : Colors.grey[400],
                                         size: 32,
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
                  
                  // LED CONTROL SECTION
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
                                                     Text(
                             'Sygnalizacja',
                             style: TextStyle(
                               color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                             ),
                           ),
                          Row(
                            children: [
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTap: () async {
                                      await HapticService.lightImpact();
                                      // Przełącz między ON/OFF
                                      final newMode = ledMode == 'ON' ? 'OFF' : 'ON';
                                      setState(() => ledMode = newMode);
                                      _sendLedCommand(newMode);
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: ledMode == 'ON' ? Colors.white : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                          if (ledMode == 'ON' && !themeProvider.isLightMode) ...[
                                            BoxShadow(
                                              color: Colors.white.withOpacity(0.5),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                          if (ledMode == 'ON' && themeProvider.isLightMode) ...[
                                            BoxShadow(
                                              color: Colors.grey[600]!.withOpacity(0.8),
                                              blurRadius: 12,
                                              spreadRadius: 4,
                                            ),
                                          ],
                                        ],
                                      ),
                                      child: Icon(
                                        ledMode == 'ON' ? Icons.lightbulb : Icons.lightbulb_outline,
                                        color: ledMode == 'ON' ? Colors.white : Colors.grey[400],
                                        size: 28,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 12),
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTap: () async {
                                      await HapticService.lightImpact();
                                      setState(() => ledMode = 'SYNC');
                                      _sendLedCommand('SYNC');
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: ledMode == 'SYNC' ? Colors.white : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                          if (ledMode == 'SYNC' && !themeProvider.isLightMode) ...[
                                            BoxShadow(
                                              color: Colors.white.withOpacity(0.5),
                                              blurRadius: 8,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                          if (ledMode == 'SYNC' && themeProvider.isLightMode) ...[
                                            BoxShadow(
                                              color: Colors.grey[600]!.withOpacity(0.8),
                                              blurRadius: 12,
                                              spreadRadius: 4,
                                            ),
                                          ],
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.sync,
                                        color: ledMode == 'SYNC' ? Colors.white : Colors.grey[400],
                                        size: 28,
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