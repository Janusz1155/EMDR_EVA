import 'package:flutter/material.dart';
import '../services/ble_service.dart';

class BleStatusBar extends StatelessWidget {
  const BleStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: BleService().connectionStatusStream,
      builder: (context, snapshot) {
        final isConnected = snapshot.data ?? false;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isConnected ? Colors.green.withOpacity(0.15) : Colors.yellow.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isConnected ? Colors.green : Colors.yellow[800]!,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isConnected ? Icons.bluetooth_connected : Icons.bluetooth_searching,
                    color: isConnected ? Colors.green : Colors.yellow[800],
                  ),
                  const SizedBox(width: 10),
                  StreamBuilder<String>(
                    stream: BleService().deviceStatusStream,
                    builder: (context, snap) {
                      final status = snap.data ?? (isConnected ? 'Połączono' : 'Wyszukiwanie...');
                      return Text(
                        isConnected
                          ? 'Połączono: ${BleService().deviceName.isNotEmpty ? BleService().deviceName : "ESP32"}'
                          : status,
                        style: TextStyle(
                          color: isConnected ? Colors.green[900] : Colors.yellow[900],
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ],
              ),
              if (isConnected)
                TextButton.icon(
                  onPressed: () async {
                    await BleService().disconnect();
                  },
                  icon: const Icon(Icons.link_off, size: 18, color: Colors.red),
                  label: const Text('Rozłącz', style: TextStyle(color: Colors.red)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  ),
                )
              else
                TextButton.icon(
                  onPressed: () async {
                    await BleService().connect();
                  },
                  icon: const Icon(Icons.refresh, size: 18, color: Colors.teal),
                  label: const Text('Połącz', style: TextStyle(color: Colors.teal)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
} 