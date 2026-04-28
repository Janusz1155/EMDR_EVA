import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'battery_service.dart';

class BluetoothManager {
  static final BluetoothManager _instance = BluetoothManager._internal();
  factory BluetoothManager() => _instance;
  BluetoothManager._internal();

  bool _isConnected = false;
  bool _wasConnected = false; // Flaga do rozróżnienia pierwszej i drugiej sekwencji
  bool _isConnecting = false; // Flaga zapobiegająca aktualizacji statusu podczas łączenia
  String _deviceName = '';
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _commandCharacteristic;
  BluetoothCharacteristic? _responseCharacteristic;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  Timer? _reconnectTimer;
  Timer? _scanTimeoutTimer;
  
  // UUID dla serwisu i charakterystyk ESP32
  static const String SERVICE_UUID = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  static const String COMMAND_CHARACTERISTIC_UUID = "beb5483e-36e1-4688-b7f5-ea07361b26a8";
  static const String RESPONSE_CHARACTERISTIC_UUID = "beb5483e-36e1-4688-b7f5-ea07361b26a9"; // UUID dla odpowiedzi
  
  // Nazwa urządzenia ESP32 do wyszukiwania
  static const String TARGET_DEVICE_NAME = "EMDR_BOX";
  
  // Connection status
  bool get isConnected => _isConnected;
  String get deviceName => _deviceName;
  
  // Streams for UI updates
  final StreamController<bool> _connectionStatusController = StreamController<bool>.broadcast();
  final StreamController<String> _deviceStatusController = StreamController<String>.broadcast();
  final StreamController<int> _cycleCountController = StreamController<int>.broadcast();
  
  // Debouncing dla cykli - żeby nie liczyć "X" zbyt często
  DateTime? _lastCycleTime;
  static const Duration _cycleDebounceTime = Duration(milliseconds: 100);
  
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;
  Stream<String> get deviceStatusStream => _deviceStatusController.stream;
  Stream<int> get cycleCountStream => _cycleCountController.stream;
  
  // Initialize Bluetooth service
  Future<void> initialize() async {
    try {
      _deviceStatusController.add('Inicjalizacja Bluetooth...');
      
      // Check if Bluetooth is available
      if (await FlutterBluePlus.isSupported == false) {
        print('Bluetooth: Bluetooth not supported on this device');
        _deviceStatusController.add('Bluetooth nie jest obsługiwane');
        return;
      }
      
      // Check if Bluetooth is on
      if (await FlutterBluePlus.adapterState.first == BluetoothAdapterState.on) {
        print('Bluetooth: Bluetooth is on, starting auto-connect');
        await _startAutoConnect();
      } else {
        print('Bluetooth: Bluetooth is off, waiting for it to turn on');
        _deviceStatusController.add('Włącz Bluetooth');
        
        // Listen for Bluetooth state changes
        FlutterBluePlus.adapterState.listen((state) {
          if (state == BluetoothAdapterState.on) {
            print('Bluetooth: Bluetooth turned on, starting auto-connect');
            _startAutoConnect();
          }
        });
      }
    } catch (e) {
      print('Bluetooth: Error initializing: $e');
      _deviceStatusController.add('Błąd inicjalizacji Bluetooth');
    }
  }
  
  // Start automatic connection process
  Future<void> _startAutoConnect() async {
    _deviceStatusController.add('Szukam kontrolera...');
    
    try {
      // Stop any existing scan first
      try {
        await FlutterBluePlus.stopScan();
      } catch (e) {
        print('Bluetooth: Error stopping previous scan: $e');
      }
      
      // Wait a moment to ensure scan is stopped
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Start scanning with longer timeout for better device discovery
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 20));
      
      // Listen for scan results
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (ScanResult result in results) {
          // Sprawdź nazwę (jeśli dostępna)
          bool nameMatch = result.device.name.isNotEmpty && 
                          result.device.name.contains(TARGET_DEVICE_NAME);
          
          // Sprawdź UUID serwisu (jeśli dostępne)
          bool serviceMatch = result.advertisementData.serviceUuids.isNotEmpty &&
                             result.advertisementData.serviceUuids.contains(SERVICE_UUID);
          
          if (nameMatch || serviceMatch) {
            print('Bluetooth: Found target device: ${result.device.name} (UUID: ${result.device.id})');
            _deviceStatusController.add('Znaleziono: ${result.device.name.isNotEmpty ? result.device.name : "Unknown Device"}');
            
            // Stop scanning immediately when device is found
            _scanSubscription?.cancel();
            try {
              FlutterBluePlus.stopScan();
            } catch (e) {
              print('Bluetooth: Error stopping scan: $e');
            }
            
            _connectToDevice(result.device);
            return;
          }
        }
      });
      
      // Wait for scan to complete, then show appropriate message based on context
      _scanTimeoutTimer?.cancel();
      _scanTimeoutTimer = Timer(const Duration(seconds: 22), () {
        if (!_isConnected) {
          print('Bluetooth: Scan completed, no device found');
          
          // Choose message based on context
          String message;
          if (_wasConnected) {
            // Second sequence (after disconnection) - show "disconnected" message first
            message = 'Kontroler rozłączony. Sprawdź czy jest włączony i ma naładowane baterie';
          } else {
            // First sequence (app startup) - show "not found" message first
            message = 'Nie znaleziono kontrolera, Sprawdź, czy kontroler jest włączony i ma naładowane baterie.';
          }
          
          _deviceStatusController.add(message);
          
          // Show message for 25 seconds, then retry
          Timer(const Duration(seconds: 25), () {
            if (!_isConnected) {
              print('Bluetooth: Starting retry after 25 seconds of message display');
              _startAutoConnect();
            }
          });
        }
      });
      
    } catch (e) {
      print('Bluetooth: Error during scan: $e');
      _deviceStatusController.add('Błąd wyszukiwania - ponowne próby...');
      
      // Wait 5 seconds, then retry (same timing as first sequence)
      Timer(const Duration(seconds: 5), () {
        if (!_isConnected) {
          print('Bluetooth: Retrying after scan error');
          _startAutoConnect();
        }
      });
    }
  }
  
  // Connect to specific device
  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
      _isConnecting = true; // Set flag to prevent status updates during connection
      _deviceStatusController.add('Łączenie z ${device.name}...');
      
      // Connect to device
      await device.connect(timeout: const Duration(seconds: 10));
      _connectedDevice = device;
      
      // Discover services
      List<BluetoothService> services = await device.discoverServices();
      
      // Find our service
      BluetoothService? targetService;
      for (BluetoothService service in services) {
        if (service.uuid.toString().toUpperCase() == SERVICE_UUID.toUpperCase()) {
          targetService = service;
          break;
        }
      }
      
      if (targetService == null) {
        print('Bluetooth: Target service not found');
        _deviceStatusController.add('Nie znaleziono serwisu BLE');
        await device.disconnect();
        return;
      }
      
      // Find command and response characteristics
      for (BluetoothCharacteristic characteristic in targetService.characteristics) {
        print('Znaleziono charakterystykę: '
            '\\n  UUID: ${characteristic.uuid}'
            '\\n  properties: '
            'read=${characteristic.properties.read}, '
            'write=${characteristic.properties.write}, '
            'notify=${characteristic.properties.notify}, '
            'indicate=${characteristic.properties.indicate}');
        if (characteristic.uuid.toString().toUpperCase() == COMMAND_CHARACTERISTIC_UUID.toUpperCase()) {
          _commandCharacteristic = characteristic;
          print('Wybrano charakterystykę komend: ${characteristic.uuid}');
        } else if (characteristic.uuid.toString().toUpperCase() == RESPONSE_CHARACTERISTIC_UUID.toUpperCase()) {
          _responseCharacteristic = characteristic;
          print('Wybrano charakterystykę odpowiedzi: ${characteristic.uuid}');
        }
      }
      
      if (_commandCharacteristic == null) {
        print('Bluetooth: Command characteristic not found');
        _deviceStatusController.add('Nie znaleziono charakterystyki komend');
        await device.disconnect();
        return;
      }
      
      // ESP32 uses the same characteristic for both directions - setup notifications on command characteristic
      print('Bluetooth: Setting up notifications on command characteristic for ESP32 responses');
      try {
        await _setupCommandCharacteristicNotifications();
      } catch (e) {
        print('Błąd przy wywołaniu _setupCommandCharacteristicNotifications: $e');
      }
      
      // Connection successful
      _isConnected = true;
      _wasConnected = true; // Oznacz że było połączenie
      _deviceName = device.name;
      _connectionStatusController.add(true);
      
      // Update status first, before calling onConnectionEstablished
      // This prevents refreshConnectionStatus from causing flickering
      _deviceStatusController.add('Połączono z ${device.name}');
      
      // Clear connecting flag before calling onConnectionEstablished
      _isConnecting = false;
      
      // Automatycznie odbierz informację o baterii po połączeniu
      // This may call refreshConnectionStatus, but status is already set above
      BatteryService().onConnectionEstablished();
      
      // Listen for disconnection
      device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _handleDisconnection();
        }
      });
      
      return; // Success - exit the method
      
    } catch (e) {
      print('Bluetooth: Error connecting to device: $e');
      _isConnecting = false; // Clear flag on error
      _deviceStatusController.add('Błąd połączenia - sprawdź kontroler');
      
      // Wait 5 seconds, then retry (same timing as first sequence)
      Timer(const Duration(seconds: 5), () {
        if (!_isConnected) {
          print('Bluetooth: Retrying after connection error');
          _startAutoConnect();
        }
      });
    }
  }
  
  // Setup notifications on command characteristic (ESP32 uses same characteristic for both directions)
  Future<void> _setupCommandCharacteristicNotifications() async {
    try {
      if (_commandCharacteristic != null) {
        print('Próba ustawienia notyfikacji na: ${_commandCharacteristic!.uuid}');
        await _commandCharacteristic!.setNotifyValue(true);
        print('Notyfikacje ustawione!');
        // Listen for notifications
        _commandCharacteristic!.onValueReceived.listen((value) {
          final response = String.fromCharCodes(value);
          print('Bluetooth: Received response from ESP32: $response');
          
          // Handle different response types
          if (response.startsWith('BATT=')) {
            BatteryService().updateFromEsp32Response(response);
          }
          // Obsługa znaków "X" do liczenia cykli
          else if (response == 'X') {
            _addCycleSafely();
          }
          // Sprawdź czy "X" jest częścią dłuższego komunikatu (z dodatkowymi znakami)
          else if (response.contains('X') && !response.startsWith('BATT=')) {
            // Usuń wszystkie białe znaki i znaki kontrolne
            final cleanedResponse = response.replaceAll(RegExp(r'[\r\n\t\s]'), '');
            
            // Jeśli po wyczyszczeniu to tylko "X", zlicz cykl
            if (cleanedResponse == 'X') {
              _addCycleSafely();
            }
            // Sprawdź czy to "X" z dodatkowymi znakami na końcu
            else if (cleanedResponse.startsWith('X') && cleanedResponse.length > 1) {
              _addCycleSafely();
            }
            // Sprawdź czy to "X" w komunikacie o stanie
            else if (response.contains('STATE:') && response.contains('X')) {
              _addCycleSafely();
            }
          }
          // TODO: Add other response handlers as needed
        });
        print('Bluetooth: Command characteristic notifications setup complete');
      } else {
        print('Brak charakterystyki komend do ustawienia notyfikacji!');
      }
    } catch (e) {
      print('Bluetooth: Error setting up command characteristic notifications: $e');
    }
  }
  
  // Setup response characteristic notifications (legacy - not used with ESP32)
  Future<void> _setupResponseNotifications() async {
    try {
      if (_responseCharacteristic != null) {
        // Enable notifications
        await _responseCharacteristic!.setNotifyValue(true);
        
        // Listen for notifications
        _responseCharacteristic!.onValueReceived.listen((value) {
          final response = String.fromCharCodes(value);
          print('Bluetooth: Received response: $response');
          
          // Handle different response types
          if (response.startsWith('BATT=')) {
            BatteryService().updateFromEsp32Response(response);
          }
          // TODO: Add other response handlers as needed
        });
        
        print('Bluetooth: Response notifications setup complete');
      }
    } catch (e) {
      print('Bluetooth: Error setting up response notifications: $e');
    }
  }
  
  // Odśwież status połączenia (tylko jeśli nie jest już ustawiony)
  void refreshConnectionStatus() {
    // Don't refresh status during connection process to prevent flickering
    if (_isConnecting) {
      return;
    }
    
    // Don't refresh status immediately after connection to prevent flickering
    // Status is already set by _connectToDevice after successful connection
    if (_isConnected && _deviceName != null && _deviceName.isNotEmpty) {
      // Skip refresh to prevent flickering - status is already correct
      return;
    }
  }

  // Handle device disconnection
  void _handleDisconnection() {
    print('Bluetooth: Device disconnected, starting reconnection sequence');
    _isConnected = false;
    _isConnecting = false; // Clear connecting flag
    _connectedDevice = null;
    _commandCharacteristic = null;
    _responseCharacteristic = null;
    _deviceName = '';
    // NIE resetuj _wasConnected - potrzebujemy tej flagi dla drugiej sekwencji
    _connectionStatusController.add(false);
    _deviceStatusController.add('Rozłączono');
    
    // Reset statusu baterii gdy połączenie zostanie utracone
    BatteryService().onConnectionLost();
    
    // Cancel any existing timers to prevent conflicts
    _reconnectTimer?.cancel();
    _scanTimeoutTimer?.cancel();
    _scanSubscription?.cancel();
    
    // Stop any ongoing scan
    try {
      FlutterBluePlus.stopScan();
    } catch (e) {
      print('Bluetooth: Error stopping scan during disconnection: $e');
    }
    
    // Wait shorter time (2 seconds) before starting new scan for faster reconnection
    _reconnectTimer = Timer(const Duration(seconds: 2), () {
      if (!_isConnected) {
        print('Bluetooth: Starting auto-connect after disconnection');
        _startAutoConnect();
      }
    });
  }
  
  // Schedule reconnection attempt
  void _scheduleReconnect() {
    print('Bluetooth: Scheduling reconnection in 5 seconds');
    _reconnectTimer?.cancel();
    // Nie anuluj _scanTimeoutTimer - pozwól mu się wykonać
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (!_isConnected) {
        print('Bluetooth: Starting auto-connect after 5 second delay');
        _startAutoConnect();
      }
    });
  }
  
  // Manual connect (for CONNECT button)
  Future<bool> connect() async {
    if (_isConnected) {
      return true;
    }
    
    await _startAutoConnect();
    return _isConnected;
  }
  
  // Connect to specific device (for device selection screen)
  Future<bool> connectToSpecificDevice(BluetoothDevice device) async {
    print('Bluetooth: Starting connection to specific device: ${device.name}');
    
    if (_isConnected) {
      print('Bluetooth: Already connected, disconnecting first');
      await disconnect();
    }
    
    try {
      await _connectToDevice(device);
      print('Bluetooth: Connection attempt completed, isConnected: $_isConnected');
      return _isConnected;
    } catch (e) {
      print('Bluetooth: Error connecting to specific device: $e');
      return false;
    }
  }
  
  // Manual disconnect
  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _scanTimeoutTimer?.cancel();
    _scanSubscription?.cancel();
    
    // Stop any ongoing scan
    try {
      await FlutterBluePlus.stopScan();
    } catch (e) {
      print('Bluetooth: Error stopping scan during disconnect: $e');
    }
    
    if (_connectedDevice != null) {
      try {
        await _connectedDevice!.disconnect();
      } catch (e) {
        print('Bluetooth: Error disconnecting device: $e');
      }
    }
    
    _isConnected = false;
    _isConnecting = false; // Clear connecting flag
    _connectedDevice = null;
    _commandCharacteristic = null;
    _responseCharacteristic = null;
    _deviceName = '';
    _connectionStatusController.add(false);
    _deviceStatusController.add('Rozłączono');
    
    // Wait a moment before allowing new scan to ensure clean state
    await Future.delayed(const Duration(milliseconds: 1000));
  }
  
  // Send command to ESP32
  Future<bool> _sendCommand(String command) async {
    if (!_isConnected || _commandCharacteristic == null) {
      print('Bluetooth: Not connected, cannot send command: $command');
      return false;
    }
    
    try {
      List<int> bytes = command.codeUnits;
      await _commandCharacteristic!.write(bytes);
      return true;
    } catch (e) {
      return false;
    }
  }
  
  // Public method to send any command
  Future<bool> sendCommand(String command) async {
    return await _sendCommand(command);
  }
  
  // Public method to start manual scanning (forces new scan)
  Future<void> startScanning() async {
    print('Bluetooth: Manual scan requested');
    
    // If already connected, disconnect first
    if (_isConnected) {
      await disconnect();
      // Wait a moment for clean disconnect
      await Future.delayed(const Duration(milliseconds: 1000));
    }
    
    // Cancel any existing timers and subscriptions
    _reconnectTimer?.cancel();
    _scanTimeoutTimer?.cancel();
    _scanSubscription?.cancel();
    
    // Stop any ongoing scan
    try {
      await FlutterBluePlus.stopScan();
    } catch (e) {
      print('Bluetooth: Error stopping scan: $e');
    }
    
    // Wait a moment to ensure clean state
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Start new scan
    await _startAutoConnect();
  }
  
  // Reset cycle counter
  void resetCycleCounter() {
    _cycleCountController.add(0);
    _lastCycleTime = null;
  }
  
  // Bezpieczne dodanie cyklu z debouncing
  void _addCycleSafely() {
    final now = DateTime.now();
    if (_lastCycleTime == null || 
        now.difference(_lastCycleTime!) > _cycleDebounceTime) {
      _cycleCountController.add(1);
      _lastCycleTime = now;
    }
  }
  
  // Send pulsator settings commands
  Future<bool> sendIntensity(int intensity) async {
    return await _sendCommand('INT=$intensity');
  }
  
  Future<bool> sendActivationTime(int activationTime) async {
    return await _sendCommand('ACT=$activationTime');
  }
  
  Future<bool> sendPulsationType(String type) async {
    return await _sendCommand('TYPE=$type');
  }
  
  // Send session control commands
  Future<bool> sendStartCommand() async {
    return await _sendCommand('START');
  }
  
  Future<bool> sendStopCommand() async {
    return await _sendCommand('STOP');
  }
  
  // Send all pulsator settings at once
  Future<bool> sendPulsatorSettings({
    required int intensity,
    required int activationTime,
    required String type,
  }) async {
    print('Bluetooth: Sending pulsator settings: INT=$intensity%, ACT=${activationTime}ms, TYPE=$type');
    
    // Send all settings in sequence
    final results = await Future.wait([
      sendIntensity(intensity),
      sendActivationTime(activationTime),
      sendPulsationType(type),
    ]);
    
    final success = results.every((result) => result);
    if (success) {
      print('Bluetooth: All pulsator settings sent successfully');
    } else {
      print('Bluetooth: Some pulsator settings failed to send');
    }
    
    return success;
  }
  
  // Heartbeat LED control
  Future<bool> setHeartbeatLed(bool enabled) async {
    final command = enabled ? 'HB_LED=ON' : 'HB_LED=OFF';
    print('Bluetooth: Setting heartbeat LED: $command');
    return await _sendCommand(command);
  }
  
  // Heartbeat pulsators control
  Future<bool> setHeartbeatPulsators(bool enabled) async {
    final command = enabled ? 'HB_PULS=ON' : 'HB_PULS=OFF';
    print('Bluetooth: Setting heartbeat pulsators: $command');
    return await _sendCommand(command);
  }
  
  // Power mode control (PWR command) - Logic reversed based on user feedback
  Future<bool> setPowerMode(bool allowCharging) async {
    final command = allowCharging ? 'PWR=1' : 'PWR=0';
    print('Bluetooth: Setting power mode: $command (${allowCharging ? "allow charging" : "block charging"})');
    return await _sendCommand(command);
  }
  
  // Dispose resources
  void dispose() {
    _reconnectTimer?.cancel();
    _scanTimeoutTimer?.cancel();
    _scanSubscription?.cancel();
    _connectionStatusController.close();
    _deviceStatusController.close();
    _cycleCountController.close();
  }
} 