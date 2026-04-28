import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/bluetooth_service.dart';
import '../utils/translations.dart';
import 'dart:async';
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

class HeadphonesSettingsScreen extends StatefulWidget {
  final bool initialHeadphonesEnabled;
  final int initialVolume;
  final String initialSoundType;
  const HeadphonesSettingsScreen({
    super.key,
    this.initialHeadphonesEnabled = true,
    this.initialVolume = 50,
    this.initialSoundType = 'click1',
  });

  @override
  State<HeadphonesSettingsScreen> createState() => _HeadphonesSettingsScreenState();
}

class _HeadphonesSettingsScreenState extends State<HeadphonesSettingsScreen> {
  late bool headphonesEnabled;
  late int volume;
  late String soundType;
  Timer? _stereoTimer;
  bool _isLeftChannel = true;
  bool _isOkPressed = false;

  @override
  void initState() {
    super.initState();
    headphonesEnabled = widget.initialHeadphonesEnabled;
    volume = widget.initialVolume;
    soundType = widget.initialSoundType;
    
    // Start headphones with default settings for real-time observation
    _startHeadphones();
  }
  
  @override
  void dispose() {
    // Stop headphones when leaving screen
    _stopHeadphones();
    _stopStereoTimer();
    super.dispose();
  }
  
  Future<void> _startHeadphones() async {
    // Turn off other devices first
    await BluetoothManager().sendCommand('PULS_OFF');
    await BluetoothManager().sendCommand('LAMP_OFF');
    
    // Send default period and START for real-time observation
    await BluetoothManager().sendCommand('PER=1000');
    await BluetoothManager().sendCommand('START');
    
    // Update AudioService with headphones state
    await AudioService().updateSettings(headphonesEnabled: headphonesEnabled);
    
    // Send headphones state
    if (headphonesEnabled) {
      await BluetoothManager().sendCommand('AUDIO=ON');
      // Start continuous stereo cycle
      _startStereoTimer();
    } else {
      await BluetoothManager().sendCommand('AUDIO=OFF');
    }
  }
  
  Future<void> _stopHeadphones() async {
    // Send STOP to stop headphones for real-time observation
    await BluetoothManager().sendCommand('STOP');
  }

  // Start continuous stereo cycle with PER=1000
  void _startStereoTimer() {
    if (!headphonesEnabled) return;
    
    _stopStereoTimer(); // Stop any existing timer
    
    _stereoTimer = Timer.periodic(const Duration(milliseconds: 750), (timer) async {
      if (!mounted || !headphonesEnabled) {
        _stopStereoTimer();
        return;
      }
      
      try {
        // Always update AudioService with headphones state to ensure synchronization
        await AudioService().updateSettings(
          headphonesEnabled: headphonesEnabled,
          volume: volume,
          soundType: soundType,
        );
        
        // Only play sound if headphones are enabled
        if (!headphonesEnabled) {
          print('HeadphonesSettings: Headphones disabled, skipping sound playback');
          return;
        }
        
        // Play left channel at start of cycle
        await AudioService().playSoundLeft();
        print('HeadphonesSettings: Continuous stereo - LEFT channel');
        
        // Play right channel at half cycle (375ms later)
        Timer(const Duration(milliseconds: 375), () async {
          if (mounted && headphonesEnabled) {
            await AudioService().playSoundRight();
            print('HeadphonesSettings: Continuous stereo - RIGHT channel');
          }
        });
        
      } catch (e) {
        print('HeadphonesSettings: Error in stereo cycle: $e');
      }
    });
    
    print('HeadphonesSettings: Started continuous stereo cycle PER=750');
  }

  // Stop stereo timer
  void _stopStereoTimer() {
    _stereoTimer?.cancel();
    _stereoTimer = null;
    print('HeadphonesSettings: Stopped continuous stereo cycle');
  }

  // Update settings without restarting timer (elegant solution)
  Future<void> _updateSettings() async {
    // Always update AudioService with headphones state to ensure synchronization
    await AudioService().updateSettings(
      headphonesEnabled: headphonesEnabled,
      volume: volume,
      soundType: soundType,
    );
    print('HeadphonesSettings: Updated settings (enabled: $headphonesEnabled, volume: $volume, sound: $soundType)');
    
    if (!headphonesEnabled) {
      _stopStereoTimer();
    }
  }

  Future<void> _handleBackButton() async {
    print('HeadphonesSettingsScreen: _handleBackButton - saving changes');
    print('  headphonesEnabled: $headphonesEnabled');
    print('  volume: $volume');
    print('  soundType: $soundType');
    
    _stopStereoTimer(); // Stop continuous stereo cycle
    // Uwaga: HeadphonesSettingsScreen nie używa trybu ustawczego ESP32, więc nie potrzebuje STOP
    // Zwróć dane tak jak przycisk OK
    Navigator.pop(context, {
      'headphonesEnabled': headphonesEnabled,
      'volume': volume,
      'soundType': soundType,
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
                'Słuchawki',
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
                  // 1. SŁUCHAWKI ZAŁĄCZONE/WYŁ - PRZEŁĄCZNIK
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
                             headphonesEnabled ? 'Słuchawki włączone' : 'Słuchawki wyłączone',
                             style: TextStyle(
                               color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                             ),
                           ),
                          Transform.scale(
                            scale: 0.8,
                            child: Consumer<ThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return Switch(
                                  value: headphonesEnabled,
                                  onChanged: (value) async {
                                    // Haptic feedback for switch
                                    await HapticService.switchImpact();
                                    
                                    setState(() {
                                      headphonesEnabled = value;
                                    });
                                    
                                    // Update AudioService immediately to prevent sound playback
                                    await AudioService().updateSettings(headphonesEnabled: value);
                                    
                                    // Send headphones state to ESP32
                                    if (value) {
                                      await BluetoothManager().sendCommand('AUDIO=ON');
                                      _startStereoTimer(); // Start stereo cycle
                                    } else {
                                      await BluetoothManager().sendCommand('AUDIO=OFF');
                                      _stopStereoTimer(); // Stop stereo cycle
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
                  
                  // VOLUME SECTION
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
                             'Głośność słuchawek',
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
                                        value: volume.toDouble(),
                                        min: 0,
                                        max: 100,
                                        divisions: 100,
                                        onChangeStart: (v) async {
                                          await HapticService.sliderImpact();
                                        },
                                        onChanged: (value) {
                                          setState(() {
                                            volume = value.round();
                                          });
                                        },
                                        onChangeEnd: (v) async {
                                          await HapticService.sliderImpact();
                                          // Update settings when volume changes
                                          _updateSettings();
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
                                   '$volume%',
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
                  
                  // SOUND TYPE SECTION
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
                             'Typ dźwięku',
                             style: TextStyle(
                               color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                             ),
                           ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTap: () async {
                                      await HapticService.lightImpact();
                                      setState(() {
                                        soundType = 'click1';
                                      });
                                      // Natychmiastowa aktualizacja ustawień
                                      await AudioService().updateSettings(headphonesEnabled: headphonesEnabled, volume: volume, soundType: 'click1');
                                      print('HeadphonesSettings: Updated settings (enabled: $headphonesEnabled, volume: $volume, sound: click1)');
                                    },
                                                      child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: soundType == 'click1' ? Colors.white : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                        if (soundType == 'click1' && !themeProvider.isLightMode) ...[
                          BoxShadow(
                            color: Colors.white.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                        if (soundType == 'click1' && themeProvider.isLightMode) ...[
                          BoxShadow(
                            color: Colors.grey[600]!.withOpacity(0.8),
                            blurRadius: 12,
                            spreadRadius: 4,
                          ),
                        ],
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'TON',
                          style: TextStyle(
                            color: soundType == 'click1' ? Colors.white : Colors.grey[400],
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '1',
                          style: TextStyle(
                            color: soundType == 'click1' ? Colors.white : Colors.grey[400],
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                                  );
                                },
                              ),
                                                              Consumer<ThemeProvider>(
                                  builder: (context, themeProvider, child) {
                                    return GestureDetector(
                                      onTap: () async {
                                        await HapticService.lightImpact();
                                        setState(() {
                                          soundType = 'click2';
                                        });
                                        // Natychmiastowa aktualizacja ustawień
                                        await AudioService().updateSettings(headphonesEnabled: headphonesEnabled, volume: volume, soundType: 'click2');
                                        print('HeadphonesSettings: Updated settings (enabled: $headphonesEnabled, volume: $volume, sound: click2)');
                                      },
                                      child: Container(
                                        width: 40,
                                        height: 40,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: soundType == 'click2' ? Colors.white : Colors.transparent,
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.3),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                            if (soundType == 'click2' && !themeProvider.isLightMode) ...[
                                              BoxShadow(
                                                color: Colors.white.withOpacity(0.5),
                                                blurRadius: 8,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                            if (soundType == 'click2' && themeProvider.isLightMode) ...[
                                              BoxShadow(
                                                color: Colors.grey[600]!.withOpacity(0.8),
                                                blurRadius: 12,
                                                spreadRadius: 4,
                                              ),
                                            ],
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'TON',
                                              style: TextStyle(
                                                color: soundType == 'click2' ? Colors.white : Colors.grey[400],
                                                fontSize: 8,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              '2',
                                              style: TextStyle(
                                                color: soundType == 'click2' ? Colors.white : Colors.grey[400],
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTap: () async {
                                      await HapticService.lightImpact();
                                      setState(() {
                                        soundType = 'beep1';
                                      });
                                      // Natychmiastowa aktualizacja ustawień
                                      await AudioService().updateSettings(headphonesEnabled: headphonesEnabled, volume: volume, soundType: 'beep1');
                                      print('HeadphonesSettings: Updated settings (enabled: $headphonesEnabled, volume: $volume, sound: beep1)');
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                                                              decoration: BoxDecoration(
                                          color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: soundType == 'beep1' ? Colors.white : Colors.transparent,
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.3),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                            if (soundType == 'beep1' && !themeProvider.isLightMode) ...[
                                              BoxShadow(
                                                color: Colors.white.withOpacity(0.5),
                                                blurRadius: 8,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                            if (soundType == 'beep1' && themeProvider.isLightMode) ...[
                                              BoxShadow(
                                                color: Colors.grey[600]!.withOpacity(0.8),
                                                blurRadius: 12,
                                                spreadRadius: 4,
                                              ),
                                            ],
                                          ],
                                        ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'TON',
                                            style: TextStyle(
                                              color: soundType == 'beep1' ? Colors.white : Colors.grey[400],
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            '3',
                                            style: TextStyle(
                                              color: soundType == 'beep1' ? Colors.white : Colors.grey[400],
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              Consumer<ThemeProvider>(
                                builder: (context, themeProvider, child) {
                                  return GestureDetector(
                                    onTap: () async {
                                      await HapticService.lightImpact();
                                      setState(() {
                                        soundType = 'beep2';
                                      });
                                      // Natychmiastowa aktualizacja ustawień
                                      await AudioService().updateSettings(headphonesEnabled: headphonesEnabled, volume: volume, soundType: 'beep2');
                                      print('HeadphonesSettings: Updated settings (enabled: $headphonesEnabled, volume: $volume, sound: beep2)');
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      alignment: Alignment.center,
                                                                              decoration: BoxDecoration(
                                          color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.grey[700],
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: soundType == 'beep2' ? Colors.white : Colors.transparent,
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.3),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                            if (soundType == 'beep2' && !themeProvider.isLightMode) ...[
                                              BoxShadow(
                                                color: Colors.white.withOpacity(0.5),
                                                blurRadius: 8,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                            if (soundType == 'beep2' && themeProvider.isLightMode) ...[
                                              BoxShadow(
                                                color: Colors.grey[600]!.withOpacity(0.8),
                                                blurRadius: 12,
                                                spreadRadius: 4,
                                              ),
                                            ],
                                          ],
                                        ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'TON',
                                            style: TextStyle(
                                              color: soundType == 'beep2' ? Colors.white : Colors.grey[400],
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            '4',
                                            style: TextStyle(
                                              color: soundType == 'beep2' ? Colors.white : Colors.grey[400],
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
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