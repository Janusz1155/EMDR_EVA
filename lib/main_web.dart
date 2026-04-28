import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/theme_provider.dart';

void main() {
  runApp(const ESP32ControllerApp());
}

class ESP32ControllerApp extends StatelessWidget {
  const ESP32ControllerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ESP32 BLE Controller - Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const ESP32ControllerPage(),
    );
  }
}

class ESP32ControllerPage extends StatefulWidget {
  const ESP32ControllerPage({super.key});

  @override
  State<ESP32ControllerPage> createState() => _ESP32ControllerPageState();
}

class _ESP32ControllerPageState extends State<ESP32ControllerPage> {
  // Demo State
  bool _isConnected = false;
  bool _isConnecting = false;

  // Controller State
  double _motorSpeed = 0.0;
  double _direction = 0.0;
  bool _ledEnabled = false;

  // Demo devices
  final List<Map<String, String>> _demoDevices = [
    {'name': 'ESP32_Controller_001', 'id': 'AA:BB:CC:DD:EE:FF'},
    {'name': 'ESP32_Robot_002', 'id': '11:22:33:44:55:66'},
    {'name': 'ESP32_Car_003', 'id': 'AA:11:BB:22:CC:33'},
  ];

  Future<void> _connectToDemoDevice() async {
    setState(() {
      _isConnecting = true;
    });

    // Simulate connection delay
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isConnected = true;
      _isConnecting = false;
    });

    _showSuccessSnackBar('Połączono z ESP32_Controller_001 (Demo)');
  }

  Future<void> _disconnect() async {
    setState(() {
      _isConnected = false;
    });
    _showSuccessSnackBar('Rozłączono');
  }

  void _sendCommand(String command) {
    // Demo command sending
    _showSuccessSnackBar('Wysłano: $command');
  }

  void _showErrorSnackBar(String message) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isLightMode = themeProvider.isLightMode;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: isLightMode ? Colors.black87 : Colors.white,
          ),
        ),
        backgroundColor: Colors.grey[400],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isLightMode = themeProvider.isLightMode;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: isLightMode ? Colors.black87 : Colors.white,
          ),
        ),
        backgroundColor: Colors.grey[400],
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ESP32 BLE Controller - Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDemoBanner(),
            const SizedBox(height: 24),
            _buildConnectionStatus(),
            const SizedBox(height: 24),
            _buildDeviceScanner(),
            const SizedBox(height: 24),
            if (_isConnected) ...[
              _buildMotorControl(),
              const SizedBox(height: 24),
              _buildDirectionControl(),
              const SizedBox(height: 24),
              _buildLedControl(),
              const SizedBox(height: 24),
              _buildQuickActions(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDemoBanner() {
    return Card(
      color: Colors.orange.shade100,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Colors.orange.shade800,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tryb Demo',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'To jest wersja demonstracyjna aplikacji. Funkcje BLE są symulowane.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStatus() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isConnected ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status połączenia',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    _isConnected
                        ? 'Połączono z ESP32_Controller_001 (Demo)'
                        : 'Brak połączenia',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (_isConnected)
              IconButton(
                onPressed: _disconnect,
                icon: const Icon(Icons.link_off),
                tooltip: 'Rozłącz',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceScanner() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bluetooth_searching,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Skanowanie urządzeń (Demo)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _isConnecting ? null : _connectToDemoDevice,
                  icon: _isConnecting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search),
                  label: Text(_isConnecting ? 'Łączenie...' : 'Połącz Demo'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: _demoDevices.length,
                itemBuilder: (context, index) {
                  final device = _demoDevices[index];
                  return ListTile(
                    leading: const Icon(Icons.bluetooth),
                    title: Text(device['name']!),
                    subtitle: Text(device['id']!),
                    trailing: ElevatedButton(
                      onPressed: _isConnecting ? null : _connectToDemoDevice,
                      child: _isConnecting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Połącz'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMotorControl() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.speed,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kontrola silnika',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Prędkość: ${_motorSpeed.round()}%',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Slider(
              value: _motorSpeed,
              min: -100,
              max: 100,
              divisions: 200,
              label: '${_motorSpeed.round()}%',
              onChanged: (value) {
                setState(() {
                  _motorSpeed = value;
                });
                _sendCommand('MOTOR:${value.round()}');
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _motorSpeed = 0;
                    });
                    _sendCommand('MOTOR:0');
                  },
                  child: const Text('STOP'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _motorSpeed = 50;
                    });
                    _sendCommand('MOTOR:50');
                  },
                  child: const Text('50%'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _motorSpeed = 100;
                    });
                    _sendCommand('MOTOR:100');
                  },
                  child: const Text('100%'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectionControl() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.compass_calibration,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kontrola kierunku',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Kierunek: ${_direction.round()}°',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Slider(
              value: _direction,
              min: -90,
              max: 90,
              divisions: 180,
              label: '${_direction.round()}°',
              onChanged: (value) {
                setState(() {
                  _direction = value;
                });
                _sendCommand('DIR:${value.round()}');
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _direction = -90;
                    });
                    _sendCommand('DIR:-90');
                  },
                  child: const Text('Lewo'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _direction = 0;
                    });
                    _sendCommand('DIR:0');
                  },
                  child: const Text('Środek'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _direction = 90;
                    });
                    _sendCommand('DIR:90');
                  },
                  child: const Text('Prawo'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLedControl() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kontrola LED',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('LED'),
              subtitle: Text(_ledEnabled ? 'Włączony' : 'Wyłączony'),
              value: _ledEnabled,
              onChanged: (value) {
                setState(() {
                  _ledEnabled = value;
                });
                _sendCommand('LED:${value ? 1 : 0}');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flash_on,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Szybkie akcje',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _motorSpeed = 0;
                      _direction = 0;
                      _ledEnabled = false;
                    });
                    _sendCommand('RESET');
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _sendCommand('STATUS'),
                  icon: const Icon(Icons.info),
                  label: const Text('Status'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
} 