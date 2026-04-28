import 'package:flutter/material.dart';
import '../services/bluetooth_service.dart';
import '../utils/translations.dart';
import '../services/haptic_service.dart';
import 'dart:async';
import '../services/theme_provider.dart';
import 'package:provider/provider.dart';

enum BleStatus {
  searching,
  connecting,
  connected,
  error,
}

class BleOverlay extends StatefulWidget {
  const BleOverlay({super.key});

  @override
  State<BleOverlay> createState() => _BleOverlayState();
}

class _BleOverlayState extends State<BleOverlay> with TickerProviderStateMixin {
  BleStatus _currentStatus = BleStatus.searching;
  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _pulseAnimation;
  
  int _connectionAttempts = 0;
  static const int maxConnectionAttempts = 3;
  static const Duration statusDisplayDuration = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_fadeController);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _fadeController.forward();
    _startStatusMonitoring();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _startStatusMonitoring() {
    // Nasłuchuj statusu połączenia
    BluetoothManager().connectionStatusStream.listen((isConnected) {
      if (isConnected) {
        _connectionAttempts = 0;
        _updateStatus(BleStatus.connected);
        // Auto-ukryj po 3 sekundach
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            _hideOverlay();
          }
        });
      } else {
        if (!BluetoothManager().isConnected) {
          _connectionAttempts++;
          if (_connectionAttempts >= maxConnectionAttempts) {
            _updateStatus(BleStatus.error);
          } else {
            _updateStatus(BleStatus.searching);
          }
        }
      }
    });

    // Nasłuchuj statusu urządzenia dla lepszego wykrywania etapów
    BluetoothManager().deviceStatusStream.listen((status) {
      if (mounted && !BluetoothManager().isConnected && _currentStatus != BleStatus.error) {
        if (status.contains('Znaleziono')) {
          _updateStatus(BleStatus.connecting);
        } else if (status.contains('Łączenie')) {
          _updateStatus(BleStatus.connecting);
        } else if (status.contains('Wyszukiwanie')) {
          _updateStatus(BleStatus.searching);
        }
      }
    });

    // Timer do pokazania komunikatu błędu po 15 sekundach
    Timer(const Duration(seconds: 15), () {
      if (mounted && !BluetoothManager().isConnected) {
        _updateStatus(BleStatus.error);
      }
    });
  }

  void _updateStatus(BleStatus newStatus) {
    if (mounted) {
      setState(() {
        _currentStatus = newStatus;
      });
      
      // Animacja pulsu dla statusów aktywnych
      if (newStatus == BleStatus.searching || newStatus == BleStatus.connecting) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
      
      // Krótkie wyświetlenie statusu połączenia
      if (newStatus == BleStatus.connected) {
        Future.delayed(statusDisplayDuration, () {
          if (mounted && _currentStatus == newStatus) {
            // Auto-ukryj po 3 sekundach
            Future.delayed(const Duration(seconds: 3), () {
              if (mounted) {
                _hideOverlay();
              }
            });
          }
        });
      }
    }
  }

  void _hideOverlay() {
    _fadeController.reverse().then((_) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
  }

  String _getStatusText() {
    switch (_currentStatus) {
      case BleStatus.searching:
        return Translations.tr('searching_devices');
      case BleStatus.connecting:
        return Translations.tr('ble_connecting');
      case BleStatus.connected:
        return Translations.tr('connected');
      case BleStatus.error:
        return Translations.tr('device_not_found');
    }
  }

  IconData _getStatusIcon() {
    switch (_currentStatus) {
      case BleStatus.searching:
      case BleStatus.connecting:
        return Icons.bluetooth_searching;
      case BleStatus.connected:
        return Icons.bluetooth_connected;
      case BleStatus.error:
        return Icons.bluetooth_disabled;
    }
  }

  Color _getStatusColor() {
    switch (_currentStatus) {
      case BleStatus.searching:
      case BleStatus.connecting:
        return Colors.yellow;
      case BleStatus.connected:
        return Colors.green;
      case BleStatus.error:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Material(
        color: Colors.black54,
        child: Center(
          child: SizedBox(
            width: double.infinity,
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: themeProvider.isLightMode ? Colors.white : Colors.grey[900],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: themeProvider.isLightMode ? Colors.grey[300]! : Colors.grey[700]!,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Ikona statusu z animacją pulsu lub spinner
                        if (_currentStatus == BleStatus.connected) ...[
                          Icon(
                            Icons.check_circle,
                            size: 64,
                            color: Colors.green,
                          ),
                          const SizedBox(height: 12),
                        ],
                        ScaleTransition(
                          scale: _pulseAnimation,
                          child: _currentStatus == BleStatus.searching || 
                                 _currentStatus == BleStatus.connecting || 
                                 _currentStatus == BleStatus.error
                              ? SizedBox(
                                  width: 64,
                                  height: 64,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 4,
                                    valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor()),
                                  ),
                                )
                              : _currentStatus == BleStatus.connected
                                  ? const SizedBox(width: 64, height: 64)
                                  : Icon(
                                      _getStatusIcon(),
                                      size: 64,
                                      color: _getStatusColor(),
                                    ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Tekst statusu
                        Flexible(
                          child: SingleChildScrollView(
                            child: Text(
                              _getStatusText(),
                              style: TextStyle(
                                fontSize: 18,
                                color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Informacja pomocnicza - tylko podczas wyszukiwania i błędu
                        if (_currentStatus == BleStatus.searching || _currentStatus == BleStatus.error)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: themeProvider.isLightMode 
                                ? Colors.blue.withValues(alpha: 0.1)
                                : Colors.blue.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: themeProvider.isLightMode 
                                  ? Colors.blue.withValues(alpha: 0.3)
                                  : Colors.blue.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              Translations.tr('ble_overlay_note'),
                              style: TextStyle(
                                fontSize: 14,
                                color: themeProvider.isLightMode ? Colors.blue[700] : Colors.blue,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        
                        // Przycisk zamknięcia - tylko podczas wyszukiwania i błędu
                        if (_currentStatus == BleStatus.searching || _currentStatus == BleStatus.error) ...[
                          const SizedBox(height: 24),
                          GestureDetector(
                            onTap: () async {
                              await HapticService.lightImpact();
                              _hideOverlay();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              decoration: BoxDecoration(
                                color: themeProvider.isLightMode ? Colors.grey[300] : Colors.grey[700],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                Translations.tr('close'),
                                style: TextStyle(
                                  color: themeProvider.isLightMode ? Colors.black87 : Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

void showBleOverlay(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const BleOverlay(),
  );
} 