import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleService {
  static final BleService _instance = BleService._internal();
  factory BleService() => _instance;
  BleService._internal();

  bool _isConnected = false;
  String _deviceName = '';
  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _commandCharacteristic;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  Timer? _reconnectTimer;
  
  // UUID dla serwisu i charakterystyk ESP32
  static const String SERVICE_UUID = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  static const String COMMAND_CHARACTERISTIC_UUID = "beb5483e-36e1-4688-b7f5-ea07361b26a8";
  
  // Nazwa urządzenia ESP32 do wyszukiwania
  static const String TARGET_DEVICE_NAME = "EMDR_BOX"; // Nazwa Twojego ESP32
  
  // Connection status
  bool get isConnected => _isConnected;
  String get deviceName => _deviceName;
  
  // Streams for UI updates
  final StreamController<bool> _connectionStatusController = StreamController<bool>.broadcast();
  final StreamController<String> _deviceStatusController = StreamController<String>.broadcast();
  
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;
  Stream<String> get deviceStatusStream => _deviceStatusController.stream;
  
  // Initialize BLE service
  Future<void> initialize() async {
    try {
      // Check if Bluetooth is available
      if (await FlutterBluePlus.isSupported == false) {
        print('BLE: Bluetooth not supported on this device');
        _deviceStatusController.add('Bluetooth nie jest obsługiwane');
        return;
      }
      
      // Check if Bluetooth is on
      if (await FlutterBluePlus.adapterState.first == BluetoothAdapterState.on) {
        print('BLE: Bluetooth is on, starting auto-connect');
        await _startAutoConnect();
      } else {
        print('BLE: Bluetooth is off, waiting for it to turn on');
        _deviceStatusController.add('Włącz Bluetooth');
        
        // Listen for Bluetooth state changes
        FlutterBluePlus.adapterState.listen((state) {
          if (state == BluetoothAdapterState.on) {
            print('BLE: Bluetooth turned on, starting auto-connect');
            _startAutoConnect();
          }
        });
      }
    } catch (e) {
      print('BLE: Error initializing: $e');
      _deviceStatusController.add('Błąd inicjalizacji BLE');
    }
  }
  
  // Start automatic connection process
  Future<void> _startAutoConnect() async {
    _deviceStatusController.add('Wyszukiwanie urządzenia...');
    
    try {
      // Start scanning
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
      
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
            print('BLE: Found target device: ${result.device.name} (UUID: ${result.device.id})');
            _deviceStatusController.add('Znaleziono: ${result.device.name.isNotEmpty ? result.device.name : "Unknown Device"}');
            _connectToDevice(result.device);
            return;
          }
        }
      });
      
      // If no device found after scan, schedule retry
      Timer(const Duration(seconds: 12), () {
        if (!_isConnected) {
          _deviceStatusController.add('Nie znaleziono urządzenia, ponowne wyszukiwanie...');
          _scheduleReconnect();
        }
      });
      
    } catch (e) {
      print('BLE: Error during scan: $e');
      _deviceStatusController.add('Błąd wyszukiwania');
      _scheduleReconnect();
    }
  }
  
  // Connect to specific device
  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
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
        print('BLE: Target service not found');
        _deviceStatusController.add('Nie znaleziono serwisu BLE');
        await device.disconnect();
        return;
      }
      
      // Find command characteristic
      for (BluetoothCharacteristic characteristic in targetService.characteristics) {
        if (characteristic.uuid.toString().toUpperCase() == COMMAND_CHARACTERISTIC_UUID.toUpperCase()) {
          _commandCharacteristic = characteristic;
          break;
        }
      }
      
      if (_commandCharacteristic == null) {
        print('BLE: Command characteristic not found');
        _deviceStatusController.add('Nie znaleziono charakterystyki komend');
        await device.disconnect();
        return;
      }
      
      // Connection successful
      _isConnected = true;
      _deviceName = device.name;
      _connectionStatusController.add(true);
      _deviceStatusController.add('Połączono z ${device.name}');
      print('BLE: Successfully connected to ${device.name}');
      
      // Listen for disconnection
      device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _handleDisconnection();
        }
      });
      
    } catch (e) {
      print('BLE: Error connecting to device: $e');
      _deviceStatusController.add('Błąd połączenia');
      _scheduleReconnect();
    }
  }
  
  // Handle device disconnection
  void _handleDisconnection() {
    _isConnected = false;
    _connectedDevice = null;
    _commandCharacteristic = null;
    _connectionStatusController.add(false);
    _deviceStatusController.add('Rozłączono');
    print('BLE: Device disconnected');
    
    // Try to reconnect
    _scheduleReconnect();
  }
  
  // Schedule reconnection attempt
  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (!_isConnected) {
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
  
  // Manual disconnect
  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _scanSubscription?.cancel();
    
    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
    }
    
    _isConnected = false;
    _connectedDevice = null;
    _commandCharacteristic = null;
    _connectionStatusController.add(false);
    _deviceStatusController.add('Rozłączono');
    print('BLE: Manually disconnected');
  }
  
  // Send command to ESP32
  Future<bool> _sendCommand(String command) async {
    if (!_isConnected || _commandCharacteristic == null) {
      print('BLE: Not connected, cannot send command: $command');
      return false;
    }
    
    try {
      List<int> bytes = command.codeUnits;
      await _commandCharacteristic!.write(bytes);
      print('BLE: Sent command: $command');
      return true;
    } catch (e) {
      print('BLE: Error sending command $command: $e');
      return false;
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
    print('BLE: Sending pulsator settings: INT=$intensity%, ACT=${activationTime}ms, TYPE=$type');
    
    // Send all settings in sequence
    final results = await Future.wait([
      sendIntensity(intensity),
      sendActivationTime(activationTime),
      sendPulsationType(type),
    ]);
    
    final success = results.every((result) => result);
    if (success) {
      print('BLE: All pulsator settings sent successfully');
    } else {
      print('BLE: Some pulsator settings failed to send');
    }
    
    return success;
  }
  
  // Dispose resources
  void dispose() {
    _reconnectTimer?.cancel();
    _scanSubscription?.cancel();
    _connectionStatusController.close();
    _deviceStatusController.close();
  }
} 