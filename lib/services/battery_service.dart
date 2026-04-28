import 'dart:async';
import 'package:flutter/material.dart';
import 'bluetooth_service.dart';

class BatteryService {
  static final BatteryService _instance = BatteryService._internal();
  factory BatteryService() => _instance;
  BatteryService._internal();

  final StreamController<int?> _batteryLevelController = StreamController<int?>.broadcast();
  final StreamController<double?> _batteryVoltageController = StreamController<double?>.broadcast();
  final StreamController<bool?> _chargingStatusController = StreamController<bool?>.broadcast();
  
  int? _currentBatteryLevel; // null = brak danych z ESP32
  double? _currentVoltage; // null = brak danych z ESP32
  bool? _isCharging; // null = brak danych z ESP32
  bool _hasReceivedData = false; // Czy otrzymaliśmy już dane z ESP32
  Timer? _batteryTimer; // Timer do odpytywania ESP32

  Stream<int?> get batteryLevelStream => _batteryLevelController.stream;
  Stream<double?> get batteryVoltageStream => _batteryVoltageController.stream;
  Stream<bool?> get chargingStatusStream => _chargingStatusController.stream;
  
  int? get currentBatteryLevel => _currentBatteryLevel;
  double? get currentVoltage => _currentVoltage;
  bool? get isCharging => _isCharging;
  bool get hasReceivedData => _hasReceivedData;

  // Algorytm nieliniowy dla baterii Li-Po - oblicza procent na podstawie napięcia i statusu ładowania
  int calculateBatteryPercentage(double voltage, bool isCharging) {
    if (isCharging) {
      // Algorytm podczas ładowania
      if (voltage >= 4.4) return 100;  // Maksimum podczas ładowania
      if (voltage >= 4.3) return 98;
      if (voltage >= 4.2) return 95;   // Prawie pełne
      if (voltage >= 4.1) return 85;
      if (voltage >= 4.0) return 70;
      if (voltage >= 3.9) return 55;
      if (voltage >= 3.8) return 40;
      if (voltage >= 3.7) return 25;
      if (voltage >= 3.6) return 15;
      if (voltage >= 3.5) return 8;
      if (voltage >= 3.4) return 3;
      if (voltage <= 3.0) return 0;
      return 0;
    } else {
      // Algorytm podczas rozładowania
      if (voltage >= 4.2) return 100;
      if (voltage <= 3.0) return 0;
      
      // Krzywa nieliniowa dla Li-Po
      if (voltage >= 3.7) {
        // Górna część krzywej (3.7V - 4.2V) - 40% do 100%
        return (40 + (voltage - 3.7) * 120).round().clamp(0, 100);
      } else {
        // Dolna część krzywej (3.0V - 3.7V) - 0% do 40%
        return ((voltage - 3.0) * 57.14).round().clamp(0, 100);
      }
    }
  }

  // Obsługa odpowiedzi BATT z ESP32: "BATT=4.325,100%,3,1"
  void updateFromEsp32Response(String response) {
    try {
      print('BatteryService: Parsing response: "$response"');
      
      if (response.startsWith('BATT=')) {
        final parts = response.substring(5).split(',');
        if (parts.length >= 4) {
          final voltage = double.parse(parts[0].replaceAll('V', '')); // 4.333V -> 4.333
          final percentage = int.parse(parts[1].replaceAll('%', '')); // 100
          final charging = int.parse(parts[3]) == 1; // 1 = ładowanie ON
          
          // Sprawdź czy dane się zmieniły (filtrowanie duplikatów)
          final newBatteryLevel = calculateBatteryPercentage(voltage, charging);
          final hasChanged = !_hasReceivedData || 
                            voltage != _currentVoltage || 
                            newBatteryLevel != _currentBatteryLevel || 
                            charging != _isCharging;
          
          if (hasChanged) {
            _currentVoltage = voltage;
            _currentBatteryLevel = newBatteryLevel;
            _isCharging = charging;
            _hasReceivedData = true; // Oznacz że otrzymaliśmy dane z ESP32
            
            // Aktualizuj wszystkie streamy tylko jeśli dane się zmieniły
            _batteryVoltageController.add(_currentVoltage);
            _batteryLevelController.add(_currentBatteryLevel);
            _chargingStatusController.add(_isCharging); // Wysyła true/false, nie null
            
            // Odśwież status BLE po każdej zmianie baterii
            if (BluetoothManager().isConnected) {
              BluetoothManager().refreshConnectionStatus();
            }
            
            print('BatteryService: Updated from ESP32 - Voltage: ${_currentVoltage}V, Level: ${_currentBatteryLevel}%, Charging: $_isCharging');
          } else {
            print('BatteryService: Ignoring duplicate data - Voltage: ${voltage}V, Level: ${newBatteryLevel}%, Charging: $charging');
          }
        }
      }
      // Ignoruj ECHO: BATT - ESP32 nie wysyła rzeczywistych danych baterii przez BLE
    } catch (e) {
      print('BatteryService: Error parsing BATT response: $e');
    }
  }

  // Symulacja zmiany poziomu baterii (do testowania)
  void updateBatteryLevel(int level) {
    _currentBatteryLevel = level.clamp(0, 100);
    _batteryLevelController.add(_currentBatteryLevel);
    print('BatteryService: Battery level updated to $_currentBatteryLevel%');
  }

  // Funkcja do resetowania statusu ładowania (gdy nie ma danych)
  void resetChargingStatus() {
    _isCharging = null;
    _hasReceivedData = false;
    _chargingStatusController.add(null);
    print('BatteryService: Charging status reset to null');
  }

  // Pobierz ikonę baterii na podstawie poziomu i statusu ładowania
  IconData getBatteryIcon(int? level, {bool? isCharging}) {
    // Jeśli nie mamy danych z ESP32, pokaż ikonę "brak danych"
    if (level == null || !_hasReceivedData) {
      return Icons.battery_unknown;
    }
    
    final charging = isCharging ?? _isCharging ?? false;
    
    if (charging) {
      return Icons.battery_charging_full;
    }
    
    if (level >= 90) return Icons.battery_full;
    if (level >= 70) return Icons.battery_6_bar;
    if (level >= 50) return Icons.battery_4_bar;
    if (level >= 30) return Icons.battery_2_bar;
    if (level >= 10) return Icons.battery_1_bar;
    return Icons.battery_0_bar;
  }

  // Pobierz kolor baterii na podstawie napięcia i statusu ładowania
  Color getBatteryColor({double? voltage, int? level, bool? isCharging}) {
    // Jeśli nie mamy danych z ESP32, pokaż szary kolor
    if (!_hasReceivedData) {
      return Colors.grey;
    }
    
    final v = voltage ?? _currentVoltage ?? 0.0;
    final charging = isCharging ?? _isCharging ?? false;
    
    if (charging) {
      return Colors.white; // Biały podczas ładowania
    }
    
    // Kolory bazowane na napięciu (dokładniejsze niż procent)
    if (v >= 4.0) return Colors.green;      // Wysoki poziom
    if (v >= 3.5) return Colors.orange;     // Średni poziom
    return Colors.red;                      // Niski poziom
  }



  // Inicjalizacja - rozpoczęcie odpytywania ESP32 o baterię
  void initialize() {
    print('BatteryService: Initializing battery monitoring');
    
    // Zatrzymaj poprzedni timer jeśli istnieje
    _batteryTimer?.cancel();
    
    // Uruchom timer do odpytywania ESP32 o baterię co 30 sekund
    _batteryTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      requestBatteryStatus();
    });
    
    // Pierwsze odpytywanie po 5 sekundach
    Timer(const Duration(seconds: 5), () {
      requestBatteryStatus();
    });
  }

  // Automatyczne odpytywanie o baterię po nawiązaniu połączenia
  void onConnectionEstablished() {
    print('BatteryService: Connection established, requesting battery status');
    // Odbierz informację o baterii natychmiast po połączeniu
    Timer(const Duration(milliseconds: 500), () {
      requestBatteryStatus();
    });
    
    // Dodaj częstsze odpytywanie o baterię aby wykryć zmiany statusu ładowania
    _batteryTimer?.cancel();
    _batteryTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      requestBatteryStatus();
    });
  }

  // Ręczne odpytywanie ESP32 o baterię
  void requestBatteryStatus() {
    print('BatteryService: Requesting battery status from ESP32');
    if (BluetoothManager().isConnected) {
      BluetoothManager().sendCommand('BATT');
    } else {
      print('BatteryService: Not connected to ESP32, cannot request battery status');
    }
  }

  // Reset statusu gdy połączenie zostanie utracone
  void onConnectionLost() {
    print('BatteryService: Connection lost, resetting battery status');
    _batteryTimer?.cancel();
    _hasReceivedData = false;
    _currentBatteryLevel = null;
    _currentVoltage = null;
    _isCharging = null;
    
    // Wyślij null do streamów aby zresetować UI
    _batteryLevelController.add(null);
    _batteryVoltageController.add(null);
    _chargingStatusController.add(null);
  }

  void dispose() {
    _batteryTimer?.cancel();
    _batteryLevelController.close();
    _batteryVoltageController.close();
    _chargingStatusController.close();
  }
} 