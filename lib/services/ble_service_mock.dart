import 'dart:async';

class BleServiceMock {
  static final BleServiceMock _instance = BleServiceMock._internal();
  factory BleServiceMock() => _instance;
  BleServiceMock._internal();

  bool _isConnected = false;
  String _deviceName = 'EMDR_EVA (Mock)';
  Timer? _connectionTimer;
  
  // Streams for UI updates
  final StreamController<bool> _connectionStatusController = StreamController<bool>.broadcast();
  final StreamController<String> _deviceStatusController = StreamController<String>.broadcast();
  
  Stream<bool> get connectionStatusStream => _connectionStatusController.stream;
  Stream<String> get deviceStatusStream => _deviceStatusController.stream;
  
  bool get isConnected => _isConnected;
  String get deviceName => _deviceName;
  
  // Initialize mock BLE service
  Future<void> initialize() async {
    print('MOCK BLE: Initializing...');
    _deviceStatusController.add('Symulacja BLE - wyszukiwanie...');
    
    // Simulate connection after 3 seconds
    _connectionTimer = Timer(const Duration(seconds: 3), () {
      _simulateConnection();
    });
  }
  
  void _simulateConnection() {
    _isConnected = true;
    _connectionStatusController.add(true);
    _deviceStatusController.add('Połączono z ${_deviceName} (Mock)');
    print('MOCK BLE: Connected to ${_deviceName}');
  }
  
  // Manual connect
  Future<bool> connect() async {
    if (_isConnected) return true;
    
    _deviceStatusController.add('Symulacja łączenia...');
    await Future.delayed(const Duration(seconds: 2));
    _simulateConnection();
    return true;
  }
  
  // Manual disconnect
  Future<void> disconnect() async {
    _connectionTimer?.cancel();
    _isConnected = false;
    _connectionStatusController.add(false);
    _deviceStatusController.add('Rozłączono (Mock)');
    print('MOCK BLE: Disconnected');
  }
  
  // Send commands (mock)
  Future<bool> _sendCommand(String command) async {
    if (!_isConnected) {
      print('MOCK BLE: Not connected, cannot send: $command');
      return false;
    }
    
    print('MOCK BLE: Would send command: $command');
    await Future.delayed(const Duration(milliseconds: 100));
    return true;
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
    print('MOCK BLE: Sending pulsator settings: INT=$intensity%, ACT=${activationTime}ms, TYPE=$type');
    
    final results = await Future.wait([
      sendIntensity(intensity),
      sendActivationTime(activationTime),
      sendPulsationType(type),
    ]);
    
    final success = results.every((result) => result);
    if (success) {
      print('MOCK BLE: All pulsator settings sent successfully');
    } else {
      print('MOCK BLE: Some pulsator settings failed to send');
    }
    
    return success;
  }
  
  // Dispose resources
  void dispose() {
    _connectionTimer?.cancel();
    _connectionStatusController.close();
    _deviceStatusController.close();
  }
} 