import 'package:flutter/material.dart';
import '../services/bluetooth_service.dart';
import '../services/haptic_service.dart';
import '../utils/translations.dart';
import '../services/theme_provider.dart'; // Added import for ThemeProvider
import 'package:provider/provider.dart'; // Added import for Consumer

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

class LampSettingsScreen extends StatefulWidget {
  final bool initialLampEnabled;
  final int initialBrightness;
  final String initialMode;
  final String initialColor;
  final int initialLampWidth;
  final Function(bool)? onLampStateChanged; // Callback dla aktualizacji stanu w tle

  const LampSettingsScreen({
    Key? key,
    required this.initialLampEnabled,
    required this.initialBrightness,
    required this.initialMode,
    required this.initialColor,
    required this.initialLampWidth,
    this.onLampStateChanged,
  }) : super(key: key);

  @override
  State<LampSettingsScreen> createState() => _LampSettingsScreenState();
}

class _LampSettingsScreenState extends State<LampSettingsScreen> {
  late bool lampEnabled;
  late int brightness;
  late String mode;
  late String color;
  bool _isOkPressed = false;

  // Brightness slider settings
  static const int minBrightness = 0;
  static const int maxBrightness = 100;
  static const int brightnessSteps = 21; // 0, 5, 10, ..., 100
  late int currentBrightnessStep;

  // Lamp width settings - 15 pozycji (0-14)
  static const int minLampWidth = 0;
  static const int maxLampWidth = 14;
  late int currentLampWidth;

  // Color options - 8 best colors for LED therapy
  static const Map<String, Color> colorOptions = {
    'BLUE': Colors.blue,        // 0 - Uspokajający, najpopularniejszy
    'RED': Colors.red,          // 1 - Pobudzający, stymulujący
    'GREEN': Colors.green,      // 2 - Balansujący, harmonizujący
    'YELLOW': Colors.yellow,    // 3 - Pobudzający intelekt, koncentracja
    'TEAL': Colors.teal,        // 4 - Turkusowy, uspokajający
    'MAGENTA': Colors.pink,     // 5 - Energetyzujący, kreatywny
    'WHITE': Colors.white,      // 6 - Neutralny, nie wpływa na emocje
    'ORANGE': Colors.orange,    // 7 - Energetyzujący, poprawia nastrój
  };

  // Getter dla szerokości lampy w centymetrach
  int get currentLampWidthCm {
    // Pozycja 0 → 25cm, Pozycja 14 → 70cm
    // Proporcjonalne mapowanie: 0 -> 25cm, 14 -> 70cm
    final double range = 70.0 - 25.0; // 45cm zakres
    final double step = range / maxLampWidth; // 3.21cm na krok
    return (25.0 + (currentLampWidth * step)).round();
  }

  @override
  void initState() {
    super.initState();
    lampEnabled = widget.initialLampEnabled;
    brightness = widget.initialBrightness;
    mode = widget.initialMode;
    color = widget.initialColor;
    
    // Calculate initial brightness step
    currentBrightnessStep = ((brightness - minBrightness) * (brightnessSteps - 1) / (maxBrightness - minBrightness)).round();
    
    // Inicjalizacja szerokości lampy na maksimum (100%)
    currentLampWidth = widget.initialLampWidth;
    
    // Start lamp with PER=1000 when entering screen
    _startLamp();
  }

  @override
  void dispose() {
    super.dispose();
  }
  
  void _startLamp() async {
    // Turn off other devices first
    await BluetoothManager().sendCommand('PULS_OFF');
    await BluetoothManager().sendCommand('AUDIO=OFF');
    
    // Enter setup mode for lamp
    await BluetoothManager().sendCommand('PER=1000');
    await BluetoothManager().sendCommand('LAMP_SET');
    
    // Send initial lamp settings zgodnie z aktualnym stanem z ekranu głównego
    if (lampEnabled) {
      await _sendLampCommand('LAMP_ON');
    } else {
      await _sendLampCommand('LAMP_OFF');
    }
    await _sendBrightnessCommand(currentBrightness);
    await _sendModeCommand(mode);
    await _sendColorCommand(color);
    await _sendLampWidthCommand(currentLampWidth);
  }
  
  void _stopLamp() async {
    // Exit setup mode and stop lamp
    await BluetoothManager().sendCommand('STOP');
  }

  Future<void> _sendLampCommand(String command) async {
    if (command == 'LAMP_ON') {
      await BluetoothManager().sendCommand('LAMP_ON');
    } else if (command == 'LAMP_OFF') {
      await BluetoothManager().sendCommand('LAMP_OFF');
    }
  }

  Future<void> _sendBrightnessCommand(int value) async {
    await BluetoothManager().sendCommand('BRIGHT=$value');
  }

  Future<void> _sendModeCommand(String mode) async {
    await BluetoothManager().sendCommand('LAMP=' + mode);
  }

  Future<void> _sendColorCommand(String colorName) async {
    final int colorValue = colorOptions.keys.toList().indexOf(colorName);
    await BluetoothManager().sendCommand('COLOR=$colorValue');
  }

  // Funkcja wysyłania komendy szerokości lampy
  Future<void> _sendLampWidthCommand(int widthPosition) async {
    // Konwertuj pozycję suwaka na komendę RANGE
    // Pozycja 0 → 0% → RANGE=14, Pozycja 14 → 100% → RANGE=0
    final int rangeValue = 14 - widthPosition;
    await BluetoothManager().sendCommand('RANGE=$rangeValue');
  }

  void _changeLampWidth(int newWidth) {
    setState(() {
      currentLampWidth = newWidth;
    });
    
    // Send lamp width command via BLE
    _sendLampWidthCommand(currentLampWidth);
  }

  int get currentBrightness => minBrightness + ((maxBrightness - minBrightness) * currentBrightnessStep ~/ (brightnessSteps - 1));

  void _changeBrightnessStep(int delta) {
    setState(() {
      currentBrightnessStep = (currentBrightnessStep + delta).clamp(0, brightnessSteps - 1);
    });
    
    // Send brightness command via BLE
    _sendBrightnessCommand(currentBrightness);
  }

  Future<void> _handleBackButton() async {
    print('LampSettingsScreen: _handleBackButton - saving changes');
    print('  lampEnabled: $lampEnabled');
    print('  brightness: $currentBrightness');
    print('  mode: $mode');
    print('  color: $color');
    print('  lampWidth: $currentLampWidth');
    
    // Wyślij STOP przed wyjściem z trybu ustawczego
    await BluetoothManager().sendStopCommand();
    // Zwróć dane tak jak przycisk OK
    Navigator.pop(context, {
      'lampEnabled': lampEnabled,
      'brightness': currentBrightness,
      'mode': mode,
      'color': color,
      'lampWidth': currentLampWidth,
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
                Translations.tr('lamp_settings'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              iconTheme: IconThemeData(color: Theme.of(context).iconTheme.color),
            ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // LAMP ENABLE/DISABLE SECTION
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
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
                           lampEnabled ? 'Lampa włączona' : 'Lampa wyłączona',
                           style: TextStyle(
                             color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                           ),
                         ),
                        Transform.scale(
                          scale: 0.8,
                          child: Consumer<ThemeProvider>(
                            builder: (context, themeProvider, child) {
                              return Switch(
                                value: lampEnabled,
                                onChanged: (value) async {
                                  // Haptic feedback for switch
                                  await HapticService.switchImpact();
                                  
                                  setState(() => lampEnabled = value);
                                  
                                  // Wywołaj callback dla aktualizacji stanu w tle na ekranie głównym
                                  if (widget.onLampStateChanged != null) {
                                    widget.onLampStateChanged!(value);
                                  }
                                  
                                  if (value) {
                                    _sendLampCommand('LAMP_ON');
                                  } else {
                                    _sendLampCommand('LAMP_OFF');
                                  }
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
                
                // BRIGHTNESS SECTION
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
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
                           'Jasność lampy',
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
                                      value: currentBrightnessStep.toDouble(),
                                      min: 0,
                                      max: (brightnessSteps - 1).toDouble(),
                                      divisions: brightnessSteps - 1,
                                      onChangeStart: (v) async {
                                        await HapticService.sliderImpact();
                                      },
                                      onChanged: (v) {
                                        final delta = v.round() - currentBrightnessStep;
                                        _changeBrightnessStep(delta);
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
                                 '${currentBrightness}%',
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
                
                // LAMP WIDTH SECTION
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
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
                          'Szerokość lampy',
                          style: TextStyle(
                            color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Slider(
                                value: currentLampWidth.toDouble(),
                                min: minLampWidth.toDouble(),
                                max: maxLampWidth.toDouble(),
                                divisions: maxLampWidth,
                                activeColor: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.teal[400],
                                inactiveColor: themeProvider.isLightMode ? Colors.grey[300] : Colors.grey[600],
                                onChanged: (value) {
                                  _changeLampWidth(value.round());
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Container(
                              width: 60,
                              height: 48,
                              alignment: Alignment.center,
                              child: Text(
                                '${currentLampWidthCm}cm',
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
                
                // MODE SECTION
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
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
                           'Tryb pracy',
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
                                    setState(() => mode = 'SWEEP');
                                    _sendModeCommand('SWEEP');
                                   
                                    // Pokaż komunikat o zmianie trybu
                                    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                                    final isLightMode = themeProvider.isLightMode;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Tryb lampy: SWEEP',
                                          style: TextStyle(
                                            color: isLightMode ? Colors.black87 : Colors.white,
                                          ),
                                        ),
                                        duration: Duration(seconds: 1),
                                        backgroundColor: Colors.grey[400],
                                      ),
                                    );
                                  },
                                                    child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: mode == 'SWEEP' ? Colors.white : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                        if (mode == 'SWEEP' && !themeProvider.isLightMode) ...[
                          BoxShadow(
                            color: Colors.white.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                        if (mode == 'SWEEP' && themeProvider.isLightMode) ...[
                          BoxShadow(
                            color: Colors.grey[600]!.withOpacity(0.8),
                            blurRadius: 12,
                            spreadRadius: 4,
                          ),
                        ],
                      ],
                    ),
                    child: Icon(
                      Icons.compare_arrows,
                      color: mode == 'SWEEP' ? Colors.white : Colors.grey[400],
                      size: 36,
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
                                    setState(() => mode = 'BLINK');
                                    _sendModeCommand('BLINK');
                                   
                                    // Pokaż komunikat o zmianie trybu
                                    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                                    final isLightMode = themeProvider.isLightMode;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Tryb lampy: BLINK',
                                          style: TextStyle(
                                            color: isLightMode ? Colors.black87 : Colors.white,
                                          ),
                                        ),
                                        duration: Duration(seconds: 1),
                                        backgroundColor: Colors.grey[400],
                                      ),
                                    );
                                  },
                                                                     child: Container(
                                     width: 40,
                                     height: 40,
                                     alignment: Alignment.center,
                                     decoration: BoxDecoration(
                                       color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                       borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: mode == 'BLINK' ? Colors.white : Colors.transparent,
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                        if (mode == 'BLINK' && !themeProvider.isLightMode) ...[
                                          BoxShadow(
                                            color: Colors.white.withOpacity(0.5),
                                            blurRadius: 8,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                        if (mode == 'BLINK' && themeProvider.isLightMode) ...[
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
                                       color: mode == 'BLINK' ? Colors.white : Colors.grey[400],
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
                
                const SizedBox(height: 2),
                
                // COLOR SECTION
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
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
                           'Kolor lampy',
                           style: TextStyle(
                             color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                           ),
                         ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: colorOptions.entries.map((entry) {
                            final isSelected = color == entry.key;
                            return Consumer<ThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return GestureDetector(
                                  onTap: () async {
                                    await HapticService.colorButtonImpact();
                                    setState(() => color = entry.key);
                                    _sendColorCommand(entry.key);
                                  },
                                                                     child: Container(
                                     width: themeProvider.isLightMode ? 38 : 40,
                                     height: themeProvider.isLightMode ? 38 : 40,
                                                                           decoration: BoxDecoration(
                                        color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                        borderRadius: BorderRadius.circular(8),
                                       border: Border.all(
                                         color: isSelected ? Colors.white : Colors.transparent,
                                         width: 2,
                                       ),
                                       boxShadow: [
                                         BoxShadow(
                                           color: Colors.black.withOpacity(0.3),
                                           blurRadius: 4,
                                           offset: const Offset(0, 2),
                                         ),
                                         if (isSelected && !themeProvider.isLightMode) ...[
                                           BoxShadow(
                                             color: Colors.white.withOpacity(0.5),
                                             blurRadius: 8,
                                             spreadRadius: 2,
                                           ),
                                         ],
                                         if (isSelected && themeProvider.isLightMode) ...[
                                           BoxShadow(
                                             color: Colors.grey[600]!.withOpacity(0.8),
                                             blurRadius: 12,
                                             spreadRadius: 4,
                                           ),
                                         ],
                                       ],
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: entry.value,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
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
                        margin: const EdgeInsets.symmetric(horizontal: 4),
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
        );
      },
    );
  }
} 