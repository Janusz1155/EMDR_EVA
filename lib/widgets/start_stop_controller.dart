import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../services/bluetooth_service.dart';
import '../services/battery_service.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../utils/translations.dart';
import '../utils/constants.dart';
import '../services/theme_provider.dart';
import '../services/state_service.dart';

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

class StartStopController extends StatefulWidget {
  final int cyclesLimit;
  final ValueChanged<int>? onCycleChanged;
  final VoidCallback? onSessionStopped;
  final ValueChanged<int>? onTimeChanged;
  final int? timeLimitSeconds;
  final Function(bool)? onBlinkChanged;
  final int? initialSpeedStep;
  final ValueChanged<int>? onSpeedChanged;
  final ValueChanged<bool>? onRunningStateChanged;
  final Future<bool> Function()? onBeforeStart;
  final Future<void> Function()? onSendDeviceCommands;
  
  const StartStopController({
    super.key,
    required this.cyclesLimit,
    this.onCycleChanged,
    this.onSessionStopped,
    this.onTimeChanged,
    this.timeLimitSeconds,
    this.onBlinkChanged,
    this.initialSpeedStep,
    this.onSpeedChanged,
    this.onRunningStateChanged,
    this.onBeforeStart,
    this.onSendDeviceCommands,
  });

  @override
  State<StartStopController> createState() => _StartStopControllerState();
}

class _StartStopControllerState extends State<StartStopController> {
  // Tablica z charakterystyką logarytmiczną - 25 kroków, obliczone matematycznie
  static const List<int> speedValues = [
    400, 440, 485, 533, 587, 646, 711, 783, 862, 949, 1044, 1149, 1265, 1392, 1532, 1687, 1857, 2044, 2249, 2476, 2725, 3000, 3302, 3634, 4000
  ];
  static const int steps = 25; // Liczba kroków w tablicy
  int currentStep = 10; // Domyślny krok prędkości
  bool running = false;
  int sentCycles = 0; // Liczba wysłanych cykli (nie używane w nowej logice)
  int receivedCycles = 0; // Liczba cykli otrzymanych z ESP32 (znaki "X")
  int elapsedSeconds = 0;
  Timer? _commandTimer;
  Timer? _timeTimer;
  StreamSubscription<int>? _cycleSubscription; // Subskrypcja cykli z ESP32
  bool blink = false;
  
  // Stan dla animacji dotknięcia klawiszy prędkości
  bool isMinusPressed = false;
  bool isPlusPressed = false;
  bool isStartPressed = false;
  bool isStopPressed = false;
  bool isPanicPressed = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialSpeedStep != null) {
      currentStep = widget.initialSpeedStep!;
    }
    
    // Subskrypcja cykli z ESP32
    _cycleSubscription = BluetoothManager().cycleCountStream.listen((cycleIncrement) {
      if (cycleIncrement == 0) {
        // Reset licznika
        setState(() {
          receivedCycles = 0;
        });
        widget.onCycleChanged?.call(0);
      } else {
        // Inkrementuj licznik
        setState(() {
          receivedCycles += cycleIncrement;
        });
        widget.onCycleChanged?.call(receivedCycles);
        
        // Odtwórz dźwięk przy każdym cyklu (synchronizacja z ESP32)
        AudioService().playSoundAlternating(currentPeriodMs);
        
        // Sprawdź czy osiągnięto limit cykli
        if (widget.cyclesLimit > 0 && receivedCycles >= widget.cyclesLimit) {
          print('Osiągnięto limit cykli: $receivedCycles >= ${widget.cyclesLimit}');
          _stop();
        }
      }
    });
  }

  @override
  void didUpdateWidget(StartStopController oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Aktualizuj currentStep gdy initialSpeedStep się zmieni
    if (widget.initialSpeedStep != null && 
        widget.initialSpeedStep != oldWidget.initialSpeedStep) {
      setState(() {
        currentStep = widget.initialSpeedStep!;
      });
      print('StartStopController: currentStep zaktualizowany do ${widget.initialSpeedStep}');
    }
  }

  int get currentPeriodMs => speedValues[currentStep];

  void _start() async {
    print('=== _start() wywołana ===');
    print('currentStep: $currentStep');
    print('currentPeriodMs: $currentPeriodMs');
    
    // Sprawdź stan urządzeń przed uruchomieniem
    if (widget.onBeforeStart != null) {
      final canStart = await widget.onBeforeStart!();
      if (!canStart) {
        return;
      }
    }
    
    // Haptic feedback for start
    await HapticService.mediumImpact();
    
    setState(() {
      running = true;
      sentCycles = 0;
      receivedCycles = 0; // Reset licznika cykli otrzymanych z ESP32
      elapsedSeconds = 0;
    });
    
    // Informuj o zmianie stanu animacji
    widget.onRunningStateChanged?.call(true);
    
    // Reset licznika cykli w BluetoothManager
    BluetoothManager().resetCycleCounter();
    
    // Send session parameters to ESP32 before starting
    print('Wysyłanie parametrów sesji do ESP32...');
    
    // Send period parameter (send actual period in ms instead of step number)
    print('Wysyłanie PER=${currentPeriodMs}...');
    BluetoothManager().sendCommand('PER=${currentPeriodMs}');
    
    // Send cycles limit if set
    if (widget.cyclesLimit > 0) {
      print('Wysyłanie LIMIT=${widget.cyclesLimit}...');
      BluetoothManager().sendCommand('LIMIT=${widget.cyclesLimit}');
    }
    
    // Send time limit if set
    if (widget.timeLimitSeconds != null && widget.timeLimitSeconds! > 0) {
      print('Wysyłanie TIME=${widget.timeLimitSeconds}...');
      BluetoothManager().sendCommand('TIME=${widget.timeLimitSeconds}');
    }
    
    // Send device commands to active devices only
    if (widget.onSendDeviceCommands != null) {
      await widget.onSendDeviceCommands!();
    }
    
    // Send START command to begin session
    print('START komenda wysłana - rozpoczęcie sesji');
    BluetoothManager().sendStartCommand();
    
    // Start time timer - increments elapsed time every second
    _timeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!running) return;
      
      elapsedSeconds++;
      widget.onTimeChanged?.call(elapsedSeconds);
      
      // Check if we should stop based on time limit
      if (_shouldStop()) {
        _stop();
        return;
      }
    });
  }

  bool _shouldStop() {
    // If limiter is off (cyclesLimit = 0 and timeLimitSeconds = null), run indefinitely
    if (widget.cyclesLimit == 0 && widget.timeLimitSeconds == null) {
      return false;
    }
    
    // Check cycles limit (używamy receivedCycles zamiast sentCycles)
    if (widget.cyclesLimit > 0 && receivedCycles >= widget.cyclesLimit) {
      return true;
    }
    
    // Check time limit
    if (widget.timeLimitSeconds != null && widget.timeLimitSeconds! > 0 && 
        elapsedSeconds >= widget.timeLimitSeconds!) {
      return true;
    }
    
    return false;
  }

  void _stop() async {
    // Haptic feedback for stop
    await HapticService.mediumImpact();
    
    setState(() => running = false);
    _commandTimer?.cancel();
    _timeTimer?.cancel();
    
    print('STOP komenda wysłana');
    BluetoothManager().sendStopCommand();
    
    // Informuj o zmianie stanu animacji
    widget.onRunningStateChanged?.call(false);
    
    // Trigger final value display effect
    _triggerBlink();
  }

  void _triggerBlink() {
    // Show final value for 1 second before resetting
    // First, ensure blink is false so the counter is visible
    widget.onBlinkChanged?.call(false);
    
    Timer(const Duration(seconds: 1), () {
      // After 1 second, trigger the session stopped callback to reset counters
      widget.onSessionStopped?.call();
    });
  }

  void _changeStep(int delta) {
    print('=== _changeStep() wywołana ===');
    print('currentStep: $currentStep');
    print('delta: $delta');
    print('running: $running');
    setState(() {
      currentStep = (currentStep + delta).clamp(0, steps - 1);
    });
    
    // Notify parent about speed change
    widget.onSpeedChanged?.call(currentStep);
    
    // Send new period to ESP32 if running
    if (running) {
      print('Wysyłanie PER=${currentPeriodMs}...');
      BluetoothManager().sendCommand('PER=${currentPeriodMs}');
      print('PER=${currentPeriodMs} wysłane (zmiana prędkości)');
    } else {
      print('Nie wysyłam PER - sesja nie jest uruchomiona (running=false)');
    }
  }

  // Metoda do aktualizacji suwaka bez wysyłania komendy PER (tylko aktualizacja UI)
  void updateSpeedStep(int newStep) {
    print('=== updateSpeedStep() wywołana ===');
    print('currentStep: $currentStep -> newStep: $newStep');
    print('running: $running');
    
    setState(() {
      currentStep = newStep.clamp(0, steps - 1);
    });
    
    // Notify parent about speed change
    widget.onSpeedChanged?.call(currentStep);
    
    // NIE wysyłamy PER - to tylko aktualizacja UI z presetu
    print('Suwak zaktualizowany do step $currentStep (bez wysyłania PER)');
  }

  @override
  void dispose() {
    _commandTimer?.cancel();
    _timeTimer?.cancel();
    _cycleSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
        Text(Translations.tr('speed', {
          'current': (steps - currentStep).toString(),
          'total': steps.toString(),
          'period': (currentPeriodMs / 1000.0).toStringAsFixed(2),
        }), style: TextStyle(
          color: Theme.of(context).brightness == Brightness.light 
            ? Colors.black87 
            : Colors.white
        )),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTapDown: (_) async {
                await HapticService.lightImpact();
                setState(() => isMinusPressed = true);
              },
              onTapUp: (_) => setState(() => isMinusPressed = false),
              onTapCancel: () => setState(() => isMinusPressed = false),
              onTap: () => _changeStep(1),
              child: Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.teal[700]!,
                      borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isMinusPressed ? Colors.white : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: isMinusPressed ? [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ] : null,
                                 ),
                 child: const Icon(Icons.remove, color: Colors.white, size: 24),
               );
             },
           ),
           ),
            const SizedBox(width: 8),
                         Expanded(
               child: Consumer<ThemeProvider>(
                 builder: (context, themeProvider, child) {
                   return SliderTheme(
                                           data: SliderTheme.of(context).copyWith(
                        thumbShape: const RectangularSliderThumbShape(enabledThumbRadius: 12),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                        activeTrackColor: themeProvider.isLightMode 
                          ? Colors.blue[500] 
                          : Colors.teal[300],
                        inactiveTrackColor: themeProvider.isLightMode 
                          ? Colors.grey[400] 
                          : Colors.white70,
                        thumbColor: Colors.white,
                        overlayColor: Colors.white30,
                      ),
                     child: Slider(
                       value: (steps - 1 - currentStep).toDouble(),
                       min: 0,
                       max: (steps - 1).toDouble(),
                       divisions: steps - 1,
                       onChangeStart: (v) async {
                         await HapticService.sliderImpact();
                       },
                       onChanged: (v) => _changeStep((steps - 1 - v.round()) - currentStep),
                       onChangeEnd: (v) async {
                         await HapticService.sliderImpact();
                       },
                     ),
                   );
                 },
               ),
             ),
            const SizedBox(width: 8),
            GestureDetector(
              onTapDown: (_) async {
                await HapticService.lightImpact();
                setState(() => isPlusPressed = true);
              },
              onTapUp: (_) => setState(() => isPlusPressed = false),
              onTapCancel: () => setState(() => isPlusPressed = false),
              onTap: () => _changeStep(-1),
              child: Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: themeProvider.isLightMode ? const Color(0xFF314478) : Colors.teal[700]!,
                      borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isPlusPressed ? Colors.white : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: isPlusPressed ? [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ] : null,
                                 ),
                 child: const Icon(Icons.add, color: Colors.white, size: 24),
               );
             },
           ),
           ),
          ],
        ),
        const SizedBox(height: 24),
        // Klawisze START/STOP i PANIC
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Klawisz START/STOP
            StreamBuilder<bool?>(
              stream: BatteryService().chargingStatusStream,
              builder: (context, chargingSnapshot) {
                final isCharging = chargingSnapshot.data;

                // Sprawdź tryb PWR - jeśli true (PWR=1), ignoruj status ładowania
                return FutureBuilder<bool>(
                  future: StateService().getPowerMode(),
                  builder: (context, powerModeSnapshot) {
                    final allowCharging = powerModeSnapshot.data ?? false;
                    final canStart = allowCharging ? true : (isCharging != true); // Jeśli PWR=1, zawsze można uruchomić
                
                                 return Consumer<ThemeProvider>(
                   builder: (context, themeProvider, child) {
                                           return GestureDetector(
                        onTapDown: running ? (_) async {
                          await HapticService.lightImpact();
                          setState(() => isStopPressed = true);
                        } : (canStart ? (_) async {
                          await HapticService.lightImpact();
                          setState(() => isStartPressed = true);
                        } : null),
                        onTapUp: running ? (_) => setState(() => isStopPressed = false) : (_) => setState(() => isStartPressed = false),
                        onTapCancel: running ? () => setState(() => isStopPressed = false) : () => setState(() => isStartPressed = false),
                        onTap: running ? _stop : (canStart ? () async {
                          await HapticService.mediumImpact();
                          _start();
                        } : null), // null = nieaktywny
                                               child: Container(
                          width: running ? 100 : 160, // STOP ma szerokość 100, START ma 160
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: running 
                              ? Colors.red 
                              : (canStart 
                                  ? (themeProvider.isLightMode ? const Color(0xFF314478) : Colors.teal[700]!)
                                  : Colors.grey[600]!),
                            borderRadius: BorderRadius.circular(12),
                                                         boxShadow: [
                               BoxShadow(
                                 color: Colors.black.withOpacity(0.3),
                                 blurRadius: 4,
                                 offset: const Offset(0, 2),
                               ),
                               if (isStartPressed && !running) ...[
                                 BoxShadow(
                                   color: Colors.white.withOpacity(0.5),
                                   blurRadius: 8,
                                   spreadRadius: 2,
                                 ),
                               ],
                               if (isStopPressed && running && !themeProvider.isLightMode) ...[
                                 BoxShadow(
                                   color: Colors.white.withOpacity(0.5),
                                   blurRadius: 8,
                                   spreadRadius: 2,
                                 ),
                               ],
                             ],
                          ),
                         child: Text(
                           running ? Translations.tr('stop') : Translations.tr('start'),
                           style: TextStyle(
                             fontSize: running ? 20 : 24,
                             fontWeight: FontWeight.bold,
                             color: canStart ? Colors.white : Colors.grey[400],
                           ),
                         ),
                       ),
                     );
                   },
                 );
                   },
                 );
              },
            ),
            // Klawisz PANIC - tylko gdy sesja jest uruchomiona (obok STOP)
            if (running) ...[
              const SizedBox(width: 12),
                             GestureDetector(
                 onTapDown: (_) async {
                   await HapticService.lightImpact();
                   setState(() => isPanicPressed = true);
                 },
                 onTapUp: (_) => setState(() => isPanicPressed = false),
                 onTapCancel: () => setState(() => isPanicPressed = false),
                 onTap: () async {
                   await HapticService.heavyImpact();
                   print('PANIC komenda wysłana');
                   BluetoothManager().sendCommand('PANIC');
                 },
                child: Consumer<ThemeProvider>(
                  builder: (context, themeProvider, child) {
                    return Container(
                      width: 100,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.orange[700],
                        borderRadius: BorderRadius.circular(12),
                                                 boxShadow: [
                           BoxShadow(
                             color: Colors.black.withOpacity(0.3),
                             blurRadius: 4,
                             offset: const Offset(0, 2),
                           ),
                           if (isPanicPressed && !themeProvider.isLightMode) ...[
                             BoxShadow(
                               color: Colors.white.withOpacity(0.5),
                               blurRadius: 8,
                               spreadRadius: 2,
                             ),
                           ],
                         ],
                      ),
                      child: const Text(
                        '!!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),

        ],
      ),
    );
  }
} 