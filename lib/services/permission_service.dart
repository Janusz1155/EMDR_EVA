import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  // Check and request Bluetooth permissions
  Future<bool> requestBluetoothPermissions() async {
    try {
      // Check Bluetooth permissions
      final bluetoothStatus = await Permission.bluetooth.status;
      final bluetoothScanStatus = await Permission.bluetoothScan.status;
      final bluetoothConnectStatus = await Permission.bluetoothConnect.status;
      
      print('Bluetooth permissions status:');
      print('  BLUETOOTH: $bluetoothStatus');
      print('  BLUETOOTH_SCAN: $bluetoothScanStatus');
      print('  BLUETOOTH_CONNECT: $bluetoothConnectStatus');

      // Request permissions if not granted
      if (bluetoothStatus != PermissionStatus.granted) {
        final result = await Permission.bluetooth.request();
        if (result != PermissionStatus.granted) {
          print('Bluetooth permission denied');
          return false;
        }
      }

      if (bluetoothScanStatus != PermissionStatus.granted) {
        final result = await Permission.bluetoothScan.request();
        if (result != PermissionStatus.granted) {
          print('Bluetooth scan permission denied');
          return false;
        }
      }

      if (bluetoothConnectStatus != PermissionStatus.granted) {
        final result = await Permission.bluetoothConnect.request();
        if (result != PermissionStatus.granted) {
          print('Bluetooth connect permission denied');
          return false;
        }
      }

      return true;
    } catch (e) {
      print('Error requesting Bluetooth permissions: $e');
      return false;
    }
  }

  // Check and request location permissions (required for BLE scanning)
  Future<bool> requestLocationPermissions() async {
    try {
      // Check location permissions
      final locationStatus = await Permission.location.status;
      final locationWhenInUseStatus = await Permission.locationWhenInUse.status;
      
      print('Location permissions status:');
      print('  LOCATION: $locationStatus');
      print('  LOCATION_WHEN_IN_USE: $locationWhenInUseStatus');

      // Request permissions if not granted
      if (locationStatus != PermissionStatus.granted) {
        final result = await Permission.location.request();
        if (result != PermissionStatus.granted) {
          print('Location permission denied');
          return false;
        }
      }

      if (locationWhenInUseStatus != PermissionStatus.granted) {
        final result = await Permission.locationWhenInUse.request();
        if (result != PermissionStatus.granted) {
          print('Location when in use permission denied');
          return false;
        }
      }

      return true;
    } catch (e) {
      print('Error requesting location permissions: $e');
      return false;
    }
  }

  // Check all required permissions
  Future<bool> checkAllPermissions() async {
    final bluetoothOk = await requestBluetoothPermissions();
    final locationOk = await requestLocationPermissions();
    
    return bluetoothOk && locationOk;
  }

  // Get permission status for UI
  Future<Map<String, PermissionStatus>> getPermissionStatus() async {
    return {
      'bluetooth': await Permission.bluetooth.status,
      'bluetoothScan': await Permission.bluetoothScan.status,
      'bluetoothConnect': await Permission.bluetoothConnect.status,
      'location': await Permission.location.status,
      'locationWhenInUse': await Permission.locationWhenInUse.status,
    };
  }

  // Open app settings if permissions are permanently denied
  Future<void> openAppSettings() async {
    await openAppSettings();
  }
} 