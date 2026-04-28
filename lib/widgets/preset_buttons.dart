import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/preset.dart';
import '../services/preset_service.dart';
import '../services/haptic_service.dart';
import '../services/audio_service.dart';
import '../utils/translations.dart';
import '../services/theme_provider.dart';

class PresetButtons extends StatefulWidget {
  final Function(Preset) onPresetLoaded;
  final Preset currentSettings;
  
  const PresetButtons({
    super.key,
    required this.onPresetLoaded,
    required this.currentSettings,
  });

  @override
  State<PresetButtons> createState() => _PresetButtonsState();
}

class _PresetButtonsState extends State<PresetButtons> {
  List<Preset> _presets = [];
  bool _isLoading = true;
  int? _activePresetIndex;

  @override
  void initState() {
    super.initState();
    _loadPresets();
  }

  Future<void> _loadPresets() async {
    setState(() => _isLoading = true);
    final presets = await PresetService().getPresets();
    setState(() {
      _presets = presets;
      _isLoading = false;
    });
  }

  Future<void> _savePreset(int index) async {
    final preset = PresetService().createPresetFromSettings(
      name: 'Preset ${index + 1}',
      limiterActive: widget.currentSettings.limiterActive,
      setsMode: widget.currentSettings.setsMode,
      cyclesLimit: widget.currentSettings.cyclesLimit,
      minutesLimit: widget.currentSettings.minutesLimit,
      secondsLimit: widget.currentSettings.secondsLimit,
      speedStep: widget.currentSettings.speedStep,
      intensity: widget.currentSettings.intensity,
      activationTime: widget.currentSettings.activationTime,
      pulsationType: widget.currentSettings.pulsationType,
      ledMode: widget.currentSettings.ledMode,
      lampEnabled: widget.currentSettings.lampEnabled,
      lampBrightness: widget.currentSettings.lampBrightness,
      lampMode: widget.currentSettings.lampMode,
      lampColor: widget.currentSettings.lampColor,
      lampWidth: widget.currentSettings.lampWidth,
      pulsatorsEnabled: widget.currentSettings.pulsatorsEnabled,
      headphonesEnabled: widget.currentSettings.headphonesEnabled,
      headphonesVolume: widget.currentSettings.headphonesVolume,
      headphonesSoundType: widget.currentSettings.headphonesSoundType,
    );

    final success = await PresetService().savePreset(index, preset);
    if (success) {
      await _loadPresets();
      _showSnackBar(Translations.tr('preset_saved'));
    } else {
      _showSnackBar(Translations.tr('error'), isError: true);
    }
  }

  Future<void> _loadPreset(int index) async {
    if (index >= 0 && index < _presets.length) {
      final preset = _presets[index];
      widget.onPresetLoaded(preset);
      setState(() => _activePresetIndex = index);
      _showSnackBar(Translations.tr('preset_loaded'));
    }
  }



  void _showSnackBar(String message, {bool isError = false}) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isLightMode = themeProvider.isLightMode;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: isLightMode ? Colors.black87 : Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        backgroundColor: Colors.grey[400],
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height * 0.1,
          left: 20,
          right: 20,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(6, (i) => _buildPresetButton(i)),
      ),
    );
  }

  Widget _buildPresetButton(int index) {
    final preset = _presets[index];
    final isActive = _activePresetIndex == index;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        // Określ kolor ikony na podstawie motywu
        Color iconColor;
        if (isActive) {
          iconColor = Colors.white;
        } else {
          iconColor = themeProvider.isLightMode ? Colors.grey[800]! : Colors.white;
        }

        // Dla jasnego motywu używamy ElevatedButton z gradientem
        if (themeProvider.isLightMode) {
          return ElevatedButton(
            onPressed: () async {
              await HapticService.lightImpact();
              _loadPreset(index);
            },
            onLongPress: () async {
              await HapticService.mediumImpact();
              _savePreset(index);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: iconColor,
              elevation: 0, // No shadow - flat design
              shadowColor: Colors.transparent,
              padding: EdgeInsets.zero,
              minimumSize: const Size(40, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isActive 
                    ? Colors.grey[800]!.withOpacity(0.8)
                    : Colors.grey[300]!.withOpacity(0.8),
                  width: isActive ? 2 : 1,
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
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isActive
                    ? Colors.grey[800]!.withOpacity(0.6)
                    : Colors.grey[400]!.withOpacity(0.6),
                  width: 1.5,
                ),
              ),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
            ),
          );
        } else {
          // Dla ciemnego motywu używamy stylu z klawiszy + i -
          Color backgroundColor = Colors.grey[700]!; // Takie samo tło jak klawisze + i -
          Color borderColor = Colors.transparent;
          List<BoxShadow>? boxShadow;

          // Jeśli preset jest aktywny
          if (isActive) {
            borderColor = Colors.white; // Biała obwódka
            boxShadow = [
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ];
          }
          // Jeśli preset jest nieaktywny
          else {
            borderColor = Colors.transparent; // Brak obwódki
            boxShadow = null;
          }

          return GestureDetector(
            onTap: () async {
              await HapticService.lightImpact();
              _loadPreset(index);
            },
            onLongPress: () async {
              await HapticService.mediumImpact();
              _savePreset(index);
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
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
            ),
          );
        }
      },
    );
  }


} 